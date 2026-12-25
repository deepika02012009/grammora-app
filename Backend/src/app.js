const http = require('node:http');
const { URL } = require('node:url');

const {
  TOPICS,
  QUESTIONS,
  COMMUNICATION_SCENARIOS,
  VOCABULARY_WORDS,
  WRITING_PROMPTS,
  getDailyChallengeQuestions,
} = require('./content');
const {
  DEFAULT_ITERATIONS,
  generateToken,
  hashPassword,
  verifyPassword,
  isValidEmail,
} = require('./security');

const MAX_FAILED_ATTEMPTS = 5;
const LOCKOUT_MS = 30 * 1000;
const SESSION_TTL_MS = 7 * 24 * 60 * 60 * 1000;
const MAX_BODY_BYTES = 1024 * 1024;

class HttpError extends Error {
  constructor(status, message) {
    super(message);
    this.status = status;
  }
}

function sendJson(res, status, payload) {
  const body = JSON.stringify(payload);
  res.writeHead(status, {
    'Content-Type': 'application/json; charset=utf-8',
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Headers': 'Content-Type, Authorization',
    'Access-Control-Allow-Methods': 'GET, POST, PUT, PATCH, DELETE, OPTIONS',
  });
  res.end(body);
}

function readJsonBody(req) {
  return new Promise((resolve, reject) => {
    const chunks = [];
    let total = 0;

    req.on('data', (chunk) => {
      total += chunk.length;
      if (total > MAX_BODY_BYTES) {
        reject(new HttpError(413, 'Request body too large.'));
        req.destroy();
        return;
      }
      chunks.push(chunk);
    });

    req.on('end', () => {
      if (chunks.length === 0) {
        resolve({});
        return;
      }
      try {
        const raw = Buffer.concat(chunks).toString('utf8');
        resolve(raw ? JSON.parse(raw) : {});
      } catch {
        reject(new HttpError(400, 'Invalid JSON request body.'));
      }
    });

    req.on('error', () => reject(new HttpError(400, 'Failed to read body.')));
  });
}

function formatDateKey(now) {
  const y = now.getUTCFullYear();
  const m = String(now.getUTCMonth() + 1).padStart(2, '0');
  const d = String(now.getUTCDate()).padStart(2, '0');
  return `${y}-${m}-${d}`;
}

function computeStreakDays(decisionRows, now) {
  if (decisionRows.length === 0) return 0;
  const uniqueDays = new Set();
  for (const row of decisionRows) {
    const dt = new Date(row.timestamp_iso);
    if (!Number.isNaN(dt.getTime())) {
      uniqueDays.add(formatDateKey(dt));
    }
  }
  if (uniqueDays.size === 0) return 0;

  let cursor = new Date(
    Date.UTC(now.getUTCFullYear(), now.getUTCMonth(), now.getUTCDate())
  );
  if (!uniqueDays.has(formatDateKey(cursor))) {
    cursor = new Date(cursor.getTime() - 86400000);
  }

  let streak = 0;
  while (uniqueDays.has(formatDateKey(cursor))) {
    streak++;
    cursor = new Date(cursor.getTime() - 86400000);
  }
  return streak;
}

/**
 * Builds the Grammora HTTP request handler bound to the provided SQLite db.
 */
function createApp(db, options = {}) {
  const clock = options.clock || (() => new Date());

  function issueSession(userId, now) {
    const token = generateToken(32);
    const createdAt = now.toISOString();
    const expiresAt = new Date(now.getTime() + SESSION_TTL_MS).toISOString();
    db.prepare(
      `INSERT INTO sessions (token, user_id, created_at, expires_at)
       VALUES (?, ?, ?, ?)`
    ).run(token, userId, createdAt, expiresAt);
    return { token, createdAt, expiresAt };
  }

  function requireAuth(req) {
    const header = req.headers.authorization || '';
    const match = header.match(/^Bearer\s+(.+)$/i);
    if (!match) {
      throw new HttpError(401, 'Missing Bearer authorization token.');
    }
    const token = match[1].trim();
    const now = clock();
    const session = db
      .prepare(
        `SELECT s.token, s.user_id, s.expires_at, s.revoked_at,
                u.id, u.name, u.email, u.daily_goal, u.theme_mode, u.created_at
         FROM sessions s
         JOIN users u ON u.id = s.user_id
         WHERE s.token = ?`
      )
      .get(token);

    if (!session || session.revoked_at) {
      throw new HttpError(401, 'Session is invalid or logged out.');
    }
    if (new Date(session.expires_at).getTime() <= now.getTime()) {
      throw new HttpError(401, 'Session expired. Please sign in again.');
    }

    return {
      token: session.token,
      user: {
        id: session.id,
        name: session.name,
        email: session.email,
        dailyGoal: session.daily_goal,
        themeMode: session.theme_mode,
        createdAt: session.created_at,
      },
    };
  }

  function buildUserProgress(user) {
    const now = clock();
    const decisions = db
      .prepare(
        `SELECT * FROM learning_decisions WHERE user_id = ? ORDER BY timestamp_iso DESC`
      )
      .all(user.id);
    const quizResults = db
      .prepare(
        `SELECT * FROM quiz_results WHERE user_id = ? ORDER BY timestamp_iso DESC`
      )
      .all(user.id);
    const writingEntries = db
      .prepare(
        `SELECT * FROM writing_entries WHERE user_id = ? ORDER BY timestamp_iso DESC`
      )
      .all(user.id);
    const savedVocab = db
      .prepare(`SELECT word_id FROM saved_vocabulary WHERE user_id = ?`)
      .all(user.id)
      .map((r) => r.word_id);

    const grammarTitles = new Set(TOPICS.map((t) => t.title));
    const practicedGrammar = new Set(
      decisions
        .filter((d) => d.item_type === 'grammar' && grammarTitles.has(d.topic_title))
        .map((d) => d.topic_title)
    );
    const commTitles = new Set(COMMUNICATION_SCENARIOS.map((s) => s.title));
    const practicedComm = new Set(
      decisions
        .filter(
          (d) => d.item_type === 'communication' && commTitles.has(d.topic_title)
        )
        .map((d) => d.topic_title)
    );
    const practicedWriting = new Set(writingEntries.map((w) => w.prompt_id));

    const grammarRatio = practicedGrammar.size / TOPICS.length;
    const commRatio = practicedComm.size / COMMUNICATION_SCENARIOS.length;
    const vocabRatio = savedVocab.length / VOCABULARY_WORDS.length;
    const writingRatio = practicedWriting.size / WRITING_PROMPTS.length;

    const overallPercent = Math.min(
      100,
      Math.round(((grammarRatio + commRatio + vocabRatio + writingRatio) / 4) * 100)
    );

    let masteryTier = 'Explorer';
    if (overallPercent >= 75) masteryTier = 'Grammar Pro';
    else if (overallPercent >= 45) masteryTier = 'Confident Communicator';
    else if (overallPercent >= 15) masteryTier = 'Steady Builder';

    const correctDecisions = decisions.filter((d) => d.is_correct === 1).length;
    const accuracyPercent =
      decisions.length === 0
        ? 0
        : Math.round((correctDecisions / decisions.length) * 100);

    let bestQuizPercent = 0;
    for (const q of quizResults) {
      const pct =
        q.total_count === 0
          ? 0
          : Math.round((q.correct_count / q.total_count) * 100);
      if (pct > bestQuizPercent) bestQuizPercent = pct;
    }

    return {
      learnerName: user.name,
      masteryTier,
      overallPercent,
      accuracyPercent,
      totalActivities: decisions.length,
      streakDays: computeStreakDays(decisions, now),
      grammarTopicsCompleted: practicedGrammar.size,
      grammarTopicsTotal: TOPICS.length,
      communicationCompleted: practicedComm.size,
      communicationTotal: COMMUNICATION_SCENARIOS.length,
      vocabularySaved: savedVocab.length,
      vocabularyTotal: VOCABULARY_WORDS.length,
      writingCompleted: practicedWriting.size,
      writingTotal: WRITING_PROMPTS.length,
      quizzesCompleted: quizResults.length,
      bestQuizPercent,
    };
  }

  return http.createServer(async (req, res) => {
    try {
      if (req.method === 'OPTIONS') {
        sendJson(res, 204, {});
        return;
      }

      const url = new URL(req.url || '/', 'http://localhost');
      const pathname = url.pathname;
      const method = req.method || 'GET';

      // Health check
      if (method === 'GET' && pathname === '/api/health') {
        const count = db.prepare('SELECT COUNT(*) AS count FROM users').get();
        sendJson(res, 200, {
          status: 'ok',
          service: 'grammora-backend',
          database: 'sqlite',
          registeredUsers: count.count,
          timestamp: clock().toISOString(),
        });
        return;
      }

      // Public curriculum & learning content endpoints
      if (method === 'GET' && pathname === '/api/curriculum') {
        sendJson(res, 200, { topics: TOPICS, questions: QUESTIONS });
        return;
      }
      if (method === 'GET' && pathname === '/api/vocabulary') {
        sendJson(res, 200, { words: VOCABULARY_WORDS });
        return;
      }
      if (method === 'GET' && pathname === '/api/communication') {
        sendJson(res, 200, { scenarios: COMMUNICATION_SCENARIOS });
        return;
      }
      if (method === 'GET' && pathname === '/api/writing-prompts') {
        sendJson(res, 200, { prompts: WRITING_PROMPTS });
        return;
      }

      // Auth: Register
      if (method === 'POST' && pathname === '/api/auth/register') {
        const body = await readJsonBody(req);
        const name = String(body.name || '').trim();
        const email = String(body.email || '').trim().toLowerCase();
        const password = String(body.password || '');

        if (name.length < 2) {
          throw new HttpError(400, 'Full name must be at least 2 characters.');
        }
        if (!isValidEmail(email)) {
          throw new HttpError(400, 'Enter a valid email address.');
        }
        if (password.length < 6) {
          throw new HttpError(400, 'Password must be at least 6 characters.');
        }

        const existing = db
          .prepare('SELECT id FROM users WHERE email = ?')
          .get(email);
        if (existing) {
          throw new HttpError(409, 'An account with this email already exists.');
        }

        const now = clock();
        const userId = `usr-${now.getTime()}-${generateToken(6)}`;
        const salt = generateToken(16);
        const passwordHash = hashPassword(password, salt, DEFAULT_ITERATIONS);

        db.prepare(
          `INSERT INTO users (id, name, email, password_hash, salt, iterations, created_at)
           VALUES (?, ?, ?, ?, ?, ?, ?)`
        ).run(
          userId,
          name,
          email,
          passwordHash,
          salt,
          DEFAULT_ITERATIONS,
          now.toISOString()
        );

        const session = issueSession(userId, now);
        sendJson(res, 201, {
          token: session.token,
          expiresAt: session.expiresAt,
          user: {
            id: userId,
            name,
            email,
            dailyGoal: 5,
            themeMode: 'light',
            createdAt: now.toISOString(),
          },
        });
        return;
      }

      // Auth: Login with lockout
      if (method === 'POST' && pathname === '/api/auth/login') {
        const body = await readJsonBody(req);
        const email = String(body.email || '').trim().toLowerCase();
        const password = String(body.password || '');

        if (!isValidEmail(email) || !password) {
          throw new HttpError(400, 'Enter a valid email and password.');
        }

        const account = db
          .prepare('SELECT * FROM users WHERE email = ?')
          .get(email);
        if (!account) {
          hashPassword(password, 'grammora-dummy-salt', 1000);
          throw new HttpError(401, 'Invalid email or password.');
        }

        const now = clock();
        if (account.locked_until) {
          const lockedUntilMs = new Date(account.locked_until).getTime();
          if (now.getTime() < lockedUntilMs) {
            const remaining = Math.ceil((lockedUntilMs - now.getTime()) / 1000);
            throw new HttpError(
              429,
              `Too many failed attempts. Try again in ${remaining} seconds.`
            );
          }
        }

        const valid = verifyPassword(
          password,
          account.salt,
          account.iterations,
          account.password_hash
        );
        if (!valid) {
          const nextFailures = account.failed_attempts + 1;
          const shouldLock = nextFailures >= MAX_FAILED_ATTEMPTS;
          const lockedUntil = shouldLock
            ? new Date(now.getTime() + LOCKOUT_MS).toISOString()
            : null;
          db.prepare(
            `UPDATE users SET failed_attempts = ?, locked_until = ? WHERE id = ?`
          ).run(shouldLock ? 0 : nextFailures, lockedUntil, account.id);

          if (shouldLock) {
            throw new HttpError(
              429,
              'Account temporarily locked for 30 seconds due to repeated failed attempts.'
            );
          }
          throw new HttpError(
            401,
            `Invalid email or password. ${MAX_FAILED_ATTEMPTS - nextFailures} attempts remaining.`
          );
        }

        db.prepare(
          `UPDATE users SET failed_attempts = 0, locked_until = NULL WHERE id = ?`
        ).run(account.id);

        const session = issueSession(account.id, now);
        sendJson(res, 200, {
          token: session.token,
          expiresAt: session.expiresAt,
          user: {
            id: account.id,
            name: account.name,
            email: account.email,
            dailyGoal: account.daily_goal,
            themeMode: account.theme_mode,
            createdAt: account.created_at,
          },
        });
        return;
      }

      // Auth: Logout
      if (method === 'POST' && pathname === '/api/auth/logout') {
        const auth = requireAuth(req);
        db.prepare(`UPDATE sessions SET revoked_at = ? WHERE token = ?`).run(
          clock().toISOString(),
          auth.token
        );
        sendJson(res, 200, { loggedOut: true });
        return;
      }

      // Auth: Current user profile
      if (method === 'GET' && pathname === '/api/auth/me') {
        const auth = requireAuth(req);
        sendJson(res, 200, { user: auth.user });
        return;
      }

      // Preferences
      if (method === 'PATCH' && pathname === '/api/preferences') {
        const auth = requireAuth(req);
        const body = await readJsonBody(req);
        const dailyGoal =
          typeof body.dailyGoal === 'number' && body.dailyGoal > 0
            ? Math.min(50, Math.floor(body.dailyGoal))
            : auth.user.dailyGoal;
        const themeMode =
          body.themeMode === 'dark' || body.themeMode === 'light'
            ? body.themeMode
            : auth.user.themeMode;

        db.prepare(
          `UPDATE users SET daily_goal = ?, theme_mode = ? WHERE id = ?`
        ).run(dailyGoal, themeMode, auth.user.id);

        sendJson(res, 200, { dailyGoal, themeMode });
        return;
      }

      // Learning decisions (Journal & Activity)
      if (method === 'GET' && pathname === '/api/decisions') {
        const auth = requireAuth(req);
        const type = url.searchParams.get('type');
        const onlyMistakes = url.searchParams.get('onlyMistakes') === 'true';
        const onlyBookmarked = url.searchParams.get('bookmarked') === 'true';

        let rows = db
          .prepare(
            `SELECT * FROM learning_decisions WHERE user_id = ? ORDER BY timestamp_iso DESC`
          )
          .all(auth.user.id);

        if (type) rows = rows.filter((r) => r.item_type === type);
        if (onlyMistakes) rows = rows.filter((r) => r.is_correct === 0);
        if (onlyBookmarked) rows = rows.filter((r) => r.bookmarked === 1);

        sendJson(res, 200, {
          decisions: rows.map((r) => ({
            id: r.id,
            itemId: r.item_id,
            itemType: r.item_type,
            topicTitle: r.topic_title,
            promptSummary: r.prompt_summary,
            selectedChoice: r.selected_choice,
            correctChoice: r.correct_choice,
            isCorrect: r.is_correct === 1,
            explanation: r.explanation,
            userNote: r.user_note,
            bookmarked: r.bookmarked === 1,
            timestampIso: r.timestamp_iso,
          })),
        });
        return;
      }

      if (method === 'POST' && pathname === '/api/decisions') {
        const auth = requireAuth(req);
        const body = await readJsonBody(req);
        const now = clock();
        const id = String(body.id || `dec-${now.getTime()}-${generateToken(5)}`);
        const itemId = String(body.itemId || '').trim();
        const itemType = String(body.itemType || 'grammar').trim();
        const topicTitle = String(body.topicTitle || '').trim();
        const promptSummary = String(body.promptSummary || '').trim();
        const selectedChoice = String(body.selectedChoice || '').trim();
        const correctChoice = String(body.correctChoice || '').trim();
        const isCorrect = body.isCorrect ? 1 : 0;
        const explanation = String(body.explanation || '').trim();
        const userNote = String(body.userNote || '').trim();
        const bookmarked = body.bookmarked ? 1 : 0;
        const timestampIso = String(body.timestampIso || now.toISOString());

        if (!itemId || !topicTitle || !selectedChoice) {
          throw new HttpError(
            400,
            'itemId, topicTitle, and selectedChoice are required.'
          );
        }

        db.prepare(
          `INSERT OR REPLACE INTO learning_decisions
           (id, user_id, item_id, item_type, topic_title, prompt_summary,
            selected_choice, correct_choice, is_correct, explanation,
            user_note, bookmarked, timestamp_iso)
           VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`
        ).run(
          id,
          auth.user.id,
          itemId,
          itemType,
          topicTitle,
          promptSummary,
          selectedChoice,
          correctChoice,
          isCorrect,
          explanation,
          userNote,
          bookmarked,
          timestampIso
        );

        sendJson(res, 201, {
          decision: {
            id,
            itemId,
            itemType,
            topicTitle,
            promptSummary,
            selectedChoice,
            correctChoice,
            isCorrect: isCorrect === 1,
            explanation,
            userNote,
            bookmarked: bookmarked === 1,
            timestampIso,
          },
        });
        return;
      }

      const bookmarkMatch = pathname.match(/^\/api\/decisions\/([^/]+)\/bookmark$/);
      if (method === 'PATCH' && bookmarkMatch) {
        const auth = requireAuth(req);
        const decisionId = decodeURIComponent(bookmarkMatch[1]);
        const existing = db
          .prepare(
            `SELECT id, bookmarked FROM learning_decisions WHERE id = ? AND user_id = ?`
          )
          .get(decisionId, auth.user.id);
        if (!existing) {
          throw new HttpError(404, 'Decision not found.');
        }
        const nextBookmarked = existing.bookmarked === 1 ? 0 : 1;
        db.prepare(
          `UPDATE learning_decisions SET bookmarked = ? WHERE id = ? AND user_id = ?`
        ).run(nextBookmarked, decisionId, auth.user.id);
        sendJson(res, 200, { id: decisionId, bookmarked: nextBookmarked === 1 });
        return;
      }

      // Multiple-choice quiz results
      if (method === 'GET' && pathname === '/api/quizzes/results') {
        const auth = requireAuth(req);
        const rows = db
          .prepare(
            `SELECT * FROM quiz_results WHERE user_id = ? ORDER BY timestamp_iso DESC`
          )
          .all(auth.user.id);
        sendJson(res, 200, {
          results: rows.map((r) => ({
            id: r.id,
            quizTitle: r.quiz_title,
            correctCount: r.correct_count,
            totalCount: r.total_count,
            durationSeconds: r.duration_seconds,
            timed: r.timed === 1,
            timestampIso: r.timestamp_iso,
          })),
        });
        return;
      }

      if (method === 'POST' && pathname === '/api/quizzes/results') {
        const auth = requireAuth(req);
        const body = await readJsonBody(req);
        const now = clock();
        const id = String(body.id || `quiz-${now.getTime()}-${generateToken(5)}`);
        const quizTitle = String(body.quizTitle || '').trim();
        const correctCount = Number(body.correctCount);
        const totalCount = Number(body.totalCount);
        const durationSeconds = Number(body.durationSeconds || 0);
        const timed = body.timed ? 1 : 0;
        const timestampIso = String(body.timestampIso || now.toISOString());

        if (
          !quizTitle ||
          !Number.isInteger(correctCount) ||
          !Number.isInteger(totalCount) ||
          totalCount <= 0
        ) {
          throw new HttpError(400, 'Invalid quiz result payload.');
        }

        db.prepare(
          `INSERT OR REPLACE INTO quiz_results
           (id, user_id, quiz_title, correct_count, total_count, duration_seconds, timed, timestamp_iso)
           VALUES (?, ?, ?, ?, ?, ?, ?, ?)`
        ).run(
          id,
          auth.user.id,
          quizTitle,
          correctCount,
          totalCount,
          durationSeconds,
          timed,
          timestampIso
        );

        sendJson(res, 201, {
          result: {
            id,
            quizTitle,
            correctCount,
            totalCount,
            durationSeconds,
            timed: timed === 1,
            timestampIso,
          },
        });
        return;
      }

      // Saved Vocabulary Bookmarks
      if (method === 'GET' && pathname === '/api/vocabulary/saved') {
        const auth = requireAuth(req);
        const rows = db
          .prepare(`SELECT word_id FROM saved_vocabulary WHERE user_id = ?`)
          .all(auth.user.id);
        sendJson(res, 200, { wordIds: rows.map((r) => r.word_id) });
        return;
      }

      const vocabSaveMatch = pathname.match(/^\/api\/vocabulary\/saved\/([^/]+)$/);
      if (method === 'PUT' && vocabSaveMatch) {
        const auth = requireAuth(req);
        const wordId = decodeURIComponent(vocabSaveMatch[1]);
        const existing = db
          .prepare(
            `SELECT word_id FROM saved_vocabulary WHERE user_id = ? AND word_id = ?`
          )
          .get(auth.user.id, wordId);
        let saved;
        if (existing) {
          db.prepare(
            `DELETE FROM saved_vocabulary WHERE user_id = ? AND word_id = ?`
          ).run(auth.user.id, wordId);
          saved = false;
        } else {
          db.prepare(
            `INSERT INTO saved_vocabulary (user_id, word_id, created_at) VALUES (?, ?, ?)`
          ).run(auth.user.id, wordId, clock().toISOString());
          saved = true;
        }
        sendJson(res, 200, { wordId, saved });
        return;
      }

      // Writing Entries
      if (method === 'GET' && pathname === '/api/writing/entries') {
        const auth = requireAuth(req);
        const rows = db
          .prepare(
            `SELECT * FROM writing_entries WHERE user_id = ? ORDER BY timestamp_iso DESC`
          )
          .all(auth.user.id);
        sendJson(res, 200, {
          entries: rows.map((r) => ({
            id: r.id,
            promptId: r.prompt_id,
            title: r.title,
            responseText: r.response_text,
            wordCount: r.word_count,
            timestampIso: r.timestamp_iso,
          })),
        });
        return;
      }

      if (method === 'POST' && pathname === '/api/writing/entries') {
        const auth = requireAuth(req);
        const body = await readJsonBody(req);
        const now = clock();
        const id = String(body.id || `write-${now.getTime()}-${generateToken(5)}`);
        const promptId = String(body.promptId || '').trim();
        const title = String(body.title || '').trim();
        const responseText = String(body.responseText || '').trim();
        const wordCount = responseText
          .split(/\s+/)
          .filter(Boolean).length;
        const timestampIso = String(body.timestampIso || now.toISOString());

        if (!promptId || !title || wordCount < 1) {
          throw new HttpError(
            400,
            'promptId, title, and responseText are required.'
          );
        }

        db.prepare(
          `INSERT OR REPLACE INTO writing_entries
           (id, user_id, prompt_id, title, response_text, word_count, timestamp_iso)
           VALUES (?, ?, ?, ?, ?, ?, ?)`
        ).run(id, auth.user.id, promptId, title, responseText, wordCount, timestampIso);

        sendJson(res, 201, {
          entry: { id, promptId, title, responseText, wordCount, timestampIso },
        });
        return;
      }

      // Daily Grammar Challenge
      if (method === 'GET' && pathname === '/api/daily-challenge') {
        const auth = requireAuth(req);
        const dateKey =
          url.searchParams.get('date') || formatDateKey(clock());
        const questions = getDailyChallengeQuestions(dateKey);
        const progress = db
          .prepare(
            `SELECT completed_question_ids, correct_count
             FROM daily_challenges WHERE user_id = ? AND date_key = ?`
          )
          .get(auth.user.id, dateKey);

        sendJson(res, 200, {
          dateKey,
          questions,
          completedQuestionIds: progress
            ? JSON.parse(progress.completed_question_ids)
            : [],
          correctCount: progress ? progress.correct_count : 0,
        });
        return;
      }

      if (method === 'POST' && pathname === '/api/daily-challenge/answer') {
        const auth = requireAuth(req);
        const body = await readJsonBody(req);
        const now = clock();
        const dateKey = String(body.dateKey || formatDateKey(now));
        const questionId = String(body.questionId || '').trim();
        const selectedOptionIndex = Number(body.selectedOptionIndex);

        const question = QUESTIONS.find((q) => q.id === questionId);
        if (
          !question ||
          !Number.isInteger(selectedOptionIndex) ||
          selectedOptionIndex < 0 ||
          selectedOptionIndex >= question.options.length
        ) {
          throw new HttpError(400, 'Invalid daily challenge answer payload.');
        }

        const isCorrect = selectedOptionIndex === question.correctIndex;
        const existing = db
          .prepare(
            `SELECT completed_question_ids, correct_count
             FROM daily_challenges WHERE user_id = ? AND date_key = ?`
          )
          .get(auth.user.id, dateKey);

        const ids = existing
          ? JSON.parse(existing.completed_question_ids)
          : [];
        let correctCount = existing ? existing.correct_count : 0;

        if (!ids.includes(questionId)) {
          ids.push(questionId);
          if (isCorrect) correctCount += 1;
          db.prepare(
            `INSERT OR REPLACE INTO daily_challenges
             (user_id, date_key, completed_question_ids, correct_count)
             VALUES (?, ?, ?, ?)`
          ).run(auth.user.id, dateKey, JSON.stringify(ids), correctCount);
        }

        const decisionId = `dc-${questionId}-${now.getTime()}`;
        db.prepare(
          `INSERT INTO learning_decisions
           (id, user_id, item_id, item_type, topic_title, prompt_summary,
            selected_choice, correct_choice, is_correct, explanation,
            user_note, bookmarked, timestamp_iso)
           VALUES (?, ?, ?, 'grammar', ?, ?, ?, ?, ?, ?, '', 0, ?)`
        ).run(
          decisionId,
          auth.user.id,
          question.id,
          question.topicTitle,
          question.sentenceWithBlank,
          question.options[selectedOptionIndex],
          question.options[question.correctIndex],
          isCorrect ? 1 : 0,
          question.ruleExplanation,
          now.toISOString()
        );

        sendJson(res, 200, {
          dateKey,
          isCorrect,
          completedQuestionIds: ids,
          correctCount,
          ruleExplanation: question.ruleExplanation,
        });
        return;
      }

      // Individual Progress Snapshot
      if (method === 'GET' && pathname === '/api/progress') {
        const auth = requireAuth(req);
        sendJson(res, 200, { progress: buildUserProgress(auth.user) });
        return;
      }

      sendJson(res, 404, { error: `Route not found: ${method} ${pathname}` });
    } catch (err) {
      if (err instanceof HttpError) {
        sendJson(res, err.status, { error: err.message });
        return;
      }
      sendJson(res, 500, { error: 'Internal server error.' });
    }
  });
}

module.exports = { createApp };

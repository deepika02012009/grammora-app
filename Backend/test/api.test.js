const test = require('node:test');
const assert = require('node:assert/strict');

const { createApp } = require('../src/app');
const { createDatabase } = require('../src/db');

async function startTestServer(clockFn) {
  const db = createDatabase(':memory:');
  const server = createApp(db, { clock: clockFn });
  await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve));
  const address = server.address();
  const baseUrl = `http://127.0.0.1:${address.port}`;
  return {
    baseUrl,
    db,
    close: () =>
      new Promise((resolve) => {
        server.close(() => {
          db.close();
          resolve();
        });
      }),
  };
}

async function api(baseUrl, path, { method = 'GET', body, token } = {}) {
  const headers = { 'Content-Type': 'application/json' };
  if (token) headers.Authorization = `Bearer ${token}`;
  const res = await fetch(`${baseUrl}${path}`, {
    method,
    headers,
    body: body ? JSON.stringify(body) : undefined,
  });
  const json = await res.json().catch(() => ({}));
  return { status: res.status, json };
}

test('Health and public curriculum endpoints return expected datasets', async () => {
  const srv = await startTestServer();
  try {
    const health = await api(srv.baseUrl, '/api/health');
    assert.equal(health.status, 200);
    assert.equal(health.json.status, 'ok');
    assert.equal(health.json.database, 'sqlite');

    const curriculum = await api(srv.baseUrl, '/api/curriculum');
    assert.equal(curriculum.status, 200);
    assert.equal(curriculum.json.topics.length, 13);
    assert.equal(curriculum.json.questions.length, 10);

    const vocab = await api(srv.baseUrl, '/api/vocabulary');
    assert.equal(vocab.status, 200);
    assert.equal(vocab.json.words.length, 12);

    const comm = await api(srv.baseUrl, '/api/communication');
    assert.equal(comm.status, 200);
    assert.equal(comm.json.scenarios.length, 7);

    const writing = await api(srv.baseUrl, '/api/writing-prompts');
    assert.equal(writing.status, 200);
    assert.equal(writing.json.prompts.length, 5);
  } finally {
    await srv.close();
  }
});

test('Auth: register, duplicate check, brute-force lockout, login, and logout', async () => {
  let now = new Date('2026-12-25T23:30:00.000Z');
  const srv = await startTestServer(() => now);
  try {
    const reg = await api(srv.baseUrl, '/api/auth/register', {
      method: 'POST',
      body: {
        name: 'Aarav Sharma',
        email: 'aarav@example.com',
        password: 'StrongPassword1!',
      },
    });
    assert.equal(reg.status, 201);
    assert.ok(reg.json.token);
    assert.equal(reg.json.user.email, 'aarav@example.com');
    assert.equal(reg.json.user.password_hash, undefined);

    const dup = await api(srv.baseUrl, '/api/auth/register', {
      method: 'POST',
      body: {
        name: 'Another',
        email: 'aarav@example.com',
        password: 'StrongPassword1!',
      },
    });
    assert.equal(dup.status, 409);

    // Logout revokes token
    const logout = await api(srv.baseUrl, '/api/auth/logout', {
      method: 'POST',
      token: reg.json.token,
    });
    assert.equal(logout.status, 200);

    const meAfterLogout = await api(srv.baseUrl, '/api/auth/me', {
      token: reg.json.token,
    });
    assert.equal(meAfterLogout.status, 401);

    // 5 failed logins trigger 30s lockout
    for (let i = 0; i < 4; i++) {
      const fail = await api(srv.baseUrl, '/api/auth/login', {
        method: 'POST',
        body: { email: 'aarav@example.com', password: 'WrongPassword' },
      });
      assert.equal(fail.status, 401);
    }
    const locked = await api(srv.baseUrl, '/api/auth/login', {
      method: 'POST',
      body: { email: 'aarav@example.com', password: 'WrongPassword' },
    });
    assert.equal(locked.status, 429);

    // Even right password is blocked during lockout
    const blocked = await api(srv.baseUrl, '/api/auth/login', {
      method: 'POST',
      body: { email: 'aarav@example.com', password: 'StrongPassword1!' },
    });
    assert.equal(blocked.status, 429);

    // Advance past 30s -> login succeeds
    now = new Date(now.getTime() + 31000);
    const loginOk = await api(srv.baseUrl, '/api/auth/login', {
      method: 'POST',
      body: { email: 'aarav@example.com', password: 'StrongPassword1!' },
    });
    assert.equal(loginOk.status, 200);
    assert.ok(loginOk.json.token);
  } finally {
    await srv.close();
  }
});

test('Learning decisions, quizzes, vocab, writing, daily challenge, and user isolation', async () => {
  const now = new Date('2026-12-25T23:35:00.000Z');
  const srv = await startTestServer(() => now);
  try {
    const userA = await api(srv.baseUrl, '/api/auth/register', {
      method: 'POST',
      body: {
        name: 'Aarav Sharma',
        email: 'aarav@example.com',
        password: 'PasswordA1!',
      },
    });
    const tokenA = userA.json.token;

    const userB = await api(srv.baseUrl, '/api/auth/register', {
      method: 'POST',
      body: {
        name: 'Priya Nair',
        email: 'priya@example.com',
        password: 'PasswordB1!',
      },
    });
    const tokenB = userB.json.token;

    // User A records decision, toggles bookmark, saves quiz, vocab, writing, daily challenge
    const dec = await api(srv.baseUrl, '/api/decisions', {
      method: 'POST',
      token: tokenA,
      body: {
        itemId: 'q-nouns-possessive',
        itemType: 'grammar',
        topicTitle: 'Nouns: Types, Plurals & Possessives',
        promptSummary: 'We reviewed the ____ notes.',
        selectedChoice: "speaker's",
        correctChoice: "speaker's",
        isCorrect: true,
        explanation: 'Singular possessive.',
      },
    });
    assert.equal(dec.status, 201);

    const toggleBm = await api(
      srv.baseUrl,
      `/api/decisions/${dec.json.decision.id}/bookmark`,
      { method: 'PATCH', token: tokenA }
    );
    assert.equal(toggleBm.status, 200);
    assert.equal(toggleBm.json.bookmarked, true);

    const quiz = await api(srv.baseUrl, '/api/quizzes/results', {
      method: 'POST',
      token: tokenA,
      body: {
        quizTitle: 'Quick 5-Question Quiz',
        correctCount: 5,
        totalCount: 5,
        durationSeconds: 25,
        timed: true,
      },
    });
    assert.equal(quiz.status, 201);

    const vocabSave = await api(srv.baseUrl, '/api/vocabulary/saved/vocab-concise', {
      method: 'PUT',
      token: tokenA,
    });
    assert.equal(vocabSave.status, 200);
    assert.equal(vocabSave.json.saved, true);

    const write = await api(srv.baseUrl, '/api/writing/entries', {
      method: 'POST',
      token: tokenA,
      body: {
        promptId: 'write-followup-email',
        title: 'Polite Follow-Up Email',
        responseText: 'Hi Priya, could you confirm if the report looks good?',
      },
    });
    assert.equal(write.status, 201);
    assert.equal(write.json.entry.wordCount, 10);

    const dc = await api(srv.baseUrl, '/api/daily-challenge?date=2026-12-25', {
      token: tokenA,
    });
    assert.equal(dc.status, 200);
    assert.equal(dc.json.questions.length, 5);

    const dcAnswer = await api(srv.baseUrl, '/api/daily-challenge/answer', {
      method: 'POST',
      token: tokenA,
      body: {
        dateKey: '2026-12-25',
        questionId: dc.json.questions[0].id,
        selectedOptionIndex: dc.json.questions[0].correctIndex,
      },
    });
    assert.equal(dcAnswer.status, 200);
    assert.equal(dcAnswer.json.isCorrect, true);
    assert.equal(dcAnswer.json.correctCount, 1);

    const prefs = await api(srv.baseUrl, '/api/preferences', {
      method: 'PATCH',
      token: tokenA,
      body: { dailyGoal: 10, themeMode: 'dark' },
    });
    assert.equal(prefs.status, 200);
    assert.equal(prefs.json.dailyGoal, 10);

    const progressA = await api(srv.baseUrl, '/api/progress', { token: tokenA });
    assert.equal(progressA.status, 200);
    assert.equal(progressA.json.progress.learnerName, 'Aarav Sharma');
    assert.equal(progressA.json.progress.vocabularySaved, 1);
    assert.equal(progressA.json.progress.writingCompleted, 1);
    assert.equal(progressA.json.progress.quizzesCompleted, 1);
    assert.equal(progressA.json.progress.bestQuizPercent, 100);
    assert.ok(progressA.json.progress.overallPercent > 0);

    // Verify User B is completely isolated from User A's records
    const progressB = await api(srv.baseUrl, '/api/progress', { token: tokenB });
    assert.equal(progressB.status, 200);
    assert.equal(progressB.json.progress.totalActivities, 0);
    assert.equal(progressB.json.progress.vocabularySaved, 0);
    assert.equal(progressB.json.progress.writingCompleted, 0);
    assert.equal(progressB.json.progress.quizzesCompleted, 0);
    assert.equal(progressB.json.progress.overallPercent, 0);
  } finally {
    await srv.close();
  }
});

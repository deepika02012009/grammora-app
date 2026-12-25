import 'package:flutter/material.dart';

import '../data/communication_scenarios.dart';
import '../data/grammar_curriculum.dart';
import '../data/vocabulary_bank.dart';
import '../data/writing_activities.dart';
import '../models/communication_models.dart';
import '../models/grammar_models.dart';
import '../models/learning_record.dart';
import '../models/user_account.dart';
import '../models/vocabulary_models.dart';
import '../models/writing_models.dart';
import '../services/api_client.dart';
import '../services/local_storage_service.dart';
import '../services/password_security.dart';

/// Time window filter for the Learning Activity Dashboard.
enum ActivityPeriod {
  sevenDays('7 Days'),
  thirtyDays('30 Days'),
  allTime('All Time');

  const ActivityPeriod(this.label);
  final String label;
}

/// Daily count breakdown used by the 7-day activity chart.
class DailyActivityBucket {
  const DailyActivityBucket({
    required this.date,
    required this.label,
    required this.grammarCount,
    required this.communicationCount,
    required this.isToday,
  });

  final DateTime date;
  final String label;
  final int grammarCount;
  final int communicationCount;
  final bool isToday;

  int get totalCount => grammarCount + communicationCount;
}

/// Aggregated attempts and accuracy for a practiced topic or scenario.
class TopicActivitySummary {
  const TopicActivitySummary({
    required this.topicTitle,
    required this.itemType,
    required this.attempts,
    required this.correctCount,
  });

  final String topicTitle;
  final DecisionItemType itemType;
  final int attempts;
  final int correctCount;

  int get accuracyPercent =>
      attempts == 0 ? 0 : ((correctCount / attempts) * 100).round();
}

/// Individual learner progress snapshot across Grammar, Speaking, Vocab, Writing, and Quizzes.
class UserProgressSnapshot {
  const UserProgressSnapshot({
    required this.learnerName,
    required this.isSignedIn,
    required this.masteryTier,
    required this.overallPercent,
    required this.grammarTopicsCompleted,
    required this.grammarTopicsTotal,
    required this.communicationCompleted,
    required this.communicationTotal,
    required this.vocabularySaved,
    required this.vocabularyTotal,
    required this.writingCompleted,
    required this.writingTotal,
    required this.quizzesCompleted,
    required this.bestQuizPercent,
    required this.streakDays,
  });

  final String learnerName;
  final bool isSignedIn;
  final String masteryTier;
  final int overallPercent;
  final int grammarTopicsCompleted;
  final int grammarTopicsTotal;
  final int communicationCompleted;
  final int communicationTotal;
  final int vocabularySaved;
  final int vocabularyTotal;
  final int writingCompleted;
  final int writingTotal;
  final int quizzesCompleted;
  final int bestQuizPercent;
  final int streakDays;
}

/// Result returned by offline registration or login actions.
class AuthActionResult {
  const AuthActionResult({
    required this.success,
    this.errorMessage,
    this.isLockedOut = false,
  });

  final bool success;
  final String? errorMessage;
  final bool isLockedOut;
}

/// Central offline-first state controller for Grammora.
class GrammoraController extends ChangeNotifier {
  GrammoraController({
    required LocalStorageService storage,
    GrammoraApiClient? apiClient,
    DateTime Function()? clock,
  })  : _storage = storage,
        _apiClient = apiClient,
        _clock = clock ?? DateTime.now;

  static const int maxFailedAttempts = 5;
  static const Duration lockoutDuration = Duration(seconds: 30);
  static const Duration sessionDuration = Duration(days: 7);

  final LocalStorageService _storage;
  final GrammoraApiClient? _apiClient;
  final DateTime Function() _clock;

  bool _initialized = false;
  int _selectedTabIndex = 0;
  int _quickQuestionIndex = 0;
  int? _quickSelectedOptionIndex;
  bool _quickChallengeSaved = false;
  bool _guestModeActive = false;
  String? _authStatusMessage;

  AppPreferences _preferences = const AppPreferences();
  List<LearningDecision> _decisions = [];
  List<QuizResult> _quizResults = [];
  List<WritingEntry> _writingEntries = [];
  List<UserAccount> _accounts = [];
  Set<String> _savedVocabularyIds = {};
  DailyChallengeProgress? _dailyChallengeProgress;
  UserAccount? _currentUser;
  AuthSession? _activeSession;

  bool get isInitialized => _initialized;
  int get selectedTabIndex => _selectedTabIndex;
  ThemeMode get themeMode => _preferences.themeMode;
  int get dailyGoal => _preferences.dailyGoal;

  UserAccount? get currentUser => _currentUser;
  AuthSession? get activeSession => _activeSession;
  String get activeStorageUserId => _currentUser?.id ?? 'guest';
  bool get isSignedIn => _currentUser != null && _activeSession != null;
  bool get isGuestMode => _guestModeActive && !isSignedIn;
  bool get shouldShowAuthGate => !_guestModeActive && !isSignedIn;
  bool get hasRegisteredAccounts => _accounts.isNotEmpty;
  String? get authStatusMessage => _authStatusMessage;
  List<UserAccount> get registeredAccounts => List.unmodifiable(_accounts);

  List<GrammarTopic> get topics => GrammarCurriculum.topics;
  List<GrammarQuestion> get questions => GrammarCurriculum.questions;
  List<CommunicationScenario> get scenarios => CommunicationScenarios.scenarios;
  List<VocabularyWord> get vocabularyWords => VocabularyBank.words;
  List<WordPairChallenge> get wordPairChallenges => VocabularyBank.challenges;
  List<SentenceBuilderPrompt> get sentenceBuilders =>
      WritingActivities.sentenceBuilders;
  List<WritingActivityPrompt> get writingPrompts =>
      WritingActivities.writingPrompts;
  Set<String> get savedVocabularyIds => Set.unmodifiable(_savedVocabularyIds);
  List<LearningDecision> get decisions => List.unmodifiable(_decisions);
  List<QuizResult> get quizResults => List.unmodifiable(_quizResults);
  List<WritingEntry> get writingEntries => List.unmodifiable(_writingEntries);

  int? bestQuizAccuracyFor(String quizTitle) {
    final matching = _quizResults.where((r) => r.quizTitle == quizTitle);
    if (matching.isEmpty) return null;
    var best = 0;
    for (final result in matching) {
      if (result.accuracyPercent > best) best = result.accuracyPercent;
    }
    return best;
  }

  int get bestOverallQuizScore {
    if (_quizResults.isEmpty) return 0;
    var best = 0;
    for (final result in _quizResults) {
      if (result.accuracyPercent > best) best = result.accuracyPercent;
    }
    return best;
  }

  VocabularyWord get featuredVocabularyWord {
    final dayIndex = _clock().day % vocabularyWords.length;
    return vocabularyWords[dayIndex];
  }

  bool isWordSaved(String wordId) => _savedVocabularyIds.contains(wordId);

  /// Computes an individual learner progress snapshot across all learning modules.
  UserProgressSnapshot get userProgressSnapshot {
    final grammarTitles = topics.map((t) => t.title).toSet();
    final practicedGrammarTitles = _decisions
        .where(
          (d) =>
              d.itemType == DecisionItemType.grammar &&
              grammarTitles.contains(d.topicTitle),
        )
        .map((d) => d.topicTitle)
        .toSet();

    final commTitles = scenarios.map((s) => s.title).toSet();
    final practicedCommTitles = _decisions
        .where(
          (d) =>
              d.itemType == DecisionItemType.communication &&
              commTitles.contains(d.topicTitle),
        )
        .map((d) => d.topicTitle)
        .toSet();

    final writingPromptIds = _writingEntries.map((e) => e.promptId).toSet();

    final grammarRatio = topics.isEmpty
        ? 0.0
        : practicedGrammarTitles.length / topics.length;
    final commRatio = scenarios.isEmpty
        ? 0.0
        : practicedCommTitles.length / scenarios.length;
    final vocabRatio = vocabularyWords.isEmpty
        ? 0.0
        : _savedVocabularyIds.length / vocabularyWords.length;
    final writingRatio = writingPrompts.isEmpty
        ? 0.0
        : writingPromptIds.length / writingPrompts.length;

    final overallPercent =
        (((grammarRatio + commRatio + vocabRatio + writingRatio) / 4) * 100)
            .round()
            .clamp(0, 100);

    final String tier;
    if (overallPercent >= 75) {
      tier = 'Grammar Pro';
    } else if (overallPercent >= 45) {
      tier = 'Confident Communicator';
    } else if (overallPercent >= 15) {
      tier = 'Steady Builder';
    } else {
      tier = 'Explorer';
    }

    return UserProgressSnapshot(
      learnerName: _currentUser?.name ?? 'Guest Learner',
      isSignedIn: isSignedIn,
      masteryTier: tier,
      overallPercent: overallPercent,
      grammarTopicsCompleted: practicedGrammarTitles.length,
      grammarTopicsTotal: topics.length,
      communicationCompleted: practicedCommTitles.length,
      communicationTotal: scenarios.length,
      vocabularySaved: _savedVocabularyIds.length,
      vocabularyTotal: vocabularyWords.length,
      writingCompleted: writingPromptIds.length,
      writingTotal: writingPrompts.length,
      quizzesCompleted: _quizResults.length,
      bestQuizPercent: bestOverallQuizScore,
      streakDays: currentStreakDays,
    );
  }

  static const int dailyChallengeQuestionCount = 5;

  String get todayDateKey {
    final now = _clock();
    final month = now.month.toString().padLeft(2, '0');
    final day = now.day.toString().padLeft(2, '0');
    return '${now.year}-$month-$day';
  }

  /// Deterministic 5-question daily grammar challenge spanning distinct topics.
  List<GrammarQuestion> get dailyChallengeQuestions {
    final all = questions;
    if (all.length <= dailyChallengeQuestionCount) return all;
    final now = _clock();
    final daySeed = DateTime(now.year, now.month, now.day)
            .difference(DateTime(2026, 1, 1))
            .inDays
            .abs();
    final start = (daySeed * 3) % all.length;

    final selected = <GrammarQuestion>[];
    final seenTopics = <String>{};
    for (var offset = 0; offset < all.length; offset++) {
      final candidate = all[(start + offset) % all.length];
      if (seenTopics.add(candidate.topicId)) {
        selected.add(candidate);
        if (selected.length == dailyChallengeQuestionCount) break;
      }
    }
    return selected;
  }

  DailyChallengeProgress get todayChallengeProgress {
    final key = todayDateKey;
    final stored = _dailyChallengeProgress;
    if (stored != null && stored.dateKey == key) {
      return stored;
    }
    return DailyChallengeProgress(dateKey: key);
  }

  int get dailyChallengeCompletedCount =>
      todayChallengeProgress.completedQuestionIds.length;

  int get dailyChallengeCorrectCount => todayChallengeProgress.correctCount;

  bool get isDailyChallengeComplete =>
      dailyChallengeCompletedCount >= dailyChallengeQuestions.length;

  bool isDailyQuestionCompleted(String questionId) =>
      todayChallengeProgress.completedQuestionIds.contains(questionId);

  /// Deterministic grammar rule highlight for today's date.
  GrammarRule get dailyGrammarTip {
    final allRules = topics.expand((topic) => topic.rules).toList();
    final now = _clock();
    final daySeed = DateTime(now.year, now.month, now.day)
        .difference(DateTime(2026, 1, 1))
        .inDays
        .abs();
    return allRules[daySeed % allRules.length];
  }

  /// Five additional non-daily questions for bonus practice after today's sprint.
  List<GrammarQuestion> get bonusChallengeQuestions {
    final dailyIds = dailyChallengeQuestions.map((q) => q.id).toSet();
    final remaining =
        questions.where((q) => !dailyIds.contains(q.id)).take(5).toList();
    return remaining.isNotEmpty ? remaining : questions.take(5).toList();
  }

  GrammarQuestion get dailyQuickQuestion =>
      questions[_quickQuestionIndex % questions.length];
  int? get quickSelectedOptionIndex => _quickSelectedOptionIndex;
  bool get quickChallengeSaved => _quickChallengeSaved;

  /// Recommended next topic for the Home dashboard CTA.
  GrammarTopic get recommendedTopic {
    final practicedTopicTitles = _decisions.map((d) => d.topicTitle).toSet();
    for (final topic in topics) {
      if (!practicedTopicTitles.contains(topic.title)) {
        return topic;
      }
    }
    return topics.first;
  }

  int get decisionsTodayCount {
    final now = _clock();
    return _decisions.where((entry) {
      final parsed = DateTime.tryParse(entry.timestampIso);
      if (parsed == null) return false;
      return parsed.year == now.year &&
          parsed.month == now.month &&
          parsed.day == now.day;
    }).length;
  }

  double get dailyGoalProgress {
    if (dailyGoal <= 0) return 0;
    return (decisionsTodayCount / dailyGoal).clamp(0.0, 1.0);
  }

  int get accuracyPercent {
    if (_decisions.isEmpty) return 0;
    final correctCount = _decisions.where((d) => d.isCorrect).length;
    return ((correctCount / _decisions.length) * 100).round();
  }

  int get currentStreakDays {
    if (_decisions.isEmpty) return 0;
    final uniqueDays = <DateTime>{};
    for (final decision in _decisions) {
      final dt = DateTime.tryParse(decision.timestampIso);
      if (dt != null) {
        uniqueDays.add(DateTime(dt.year, dt.month, dt.day));
      }
    }
    if (uniqueDays.isEmpty) return 0;

    final now = _clock();
    var cursor = DateTime(now.year, now.month, now.day);
    if (!uniqueDays.contains(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (uniqueDays.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  /// Computes progress ratio (0..1) per skill category for the Home mastery strip.
  Map<String, double> get skillMasteryByCategory {
    final Map<String, Set<String>> titlesByCategory = {};
    for (final topic in topics) {
      titlesByCategory
          .putIfAbsent(topic.category, () => <String>{})
          .add(topic.title);
    }

    final Map<String, double> result = {};
    for (final entry in titlesByCategory.entries) {
      final matching = _decisions
          .where((d) => entry.value.contains(d.topicTitle))
          .toList();
      if (matching.isEmpty) {
        result[entry.key] = 0.0;
      } else {
        final correct = matching.where((d) => d.isCorrect).length;
        result[entry.key] = (correct / matching.length).clamp(0.15, 1.0);
      }
    }
    final commDecisions = _decisions
        .where((d) => d.itemType == DecisionItemType.communication)
        .toList();
    if (commDecisions.isEmpty) {
      result['Communication'] = 0.0;
    } else {
      final correct = commDecisions.where((d) => d.isCorrect).length;
      result['Communication'] =
          (correct / commDecisions.length).clamp(0.15, 1.0);
    }
    return result;
  }

  /// Filters recorded learning decisions by the selected time window.
  List<LearningDecision> decisionsForPeriod(ActivityPeriod period) {
    if (period == ActivityPeriod.allTime) return List.unmodifiable(_decisions);
    final now = _clock();
    final today = DateTime(now.year, now.month, now.day);
    final daysBack = period == ActivityPeriod.sevenDays ? 6 : 29;
    final cutoff = today.subtract(Duration(days: daysBack));

    return _decisions.where((entry) {
      final parsed = DateTime.tryParse(entry.timestampIso);
      if (parsed == null) return false;
      final day = DateTime(parsed.year, parsed.month, parsed.day);
      return !day.isBefore(cutoff);
    }).toList();
  }

  /// Computes accuracy percentage (0-100) for a given list of decisions.
  int accuracyForDecisions(List<LearningDecision> entries) {
    if (entries.isEmpty) return 0;
    final correct = entries.where((entry) => entry.isCorrect).length;
    return ((correct / entries.length) * 100).round();
  }

  /// Counts distinct practiced grammar topics and communication scenarios.
  int distinctTopicsPracticedCount(List<LearningDecision> entries) {
    return entries.map((entry) => entry.topicTitle).toSet().length;
  }

  /// Builds rolling 7-day activity buckets ending today for the bar chart.
  List<DailyActivityBucket> lastSevenDaysActivity() {
    const weekdayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final now = _clock();
    final today = DateTime(now.year, now.month, now.day);

    return List.generate(7, (offset) {
      final day = today.subtract(Duration(days: 6 - offset));
      var grammarCount = 0;
      var communicationCount = 0;

      for (final entry in _decisions) {
        final parsed = DateTime.tryParse(entry.timestampIso);
        if (parsed == null) continue;
        if (parsed.year == day.year &&
            parsed.month == day.month &&
            parsed.day == day.day) {
          if (entry.itemType == DecisionItemType.communication) {
            communicationCount++;
          } else {
            grammarCount++;
          }
        }
      }

      return DailyActivityBucket(
        date: day,
        label: weekdayLabels[day.weekday - 1],
        grammarCount: grammarCount,
        communicationCount: communicationCount,
        isToday: offset == 6,
      );
    });
  }

  /// Aggregates attempts and accuracy per topic/scenario within [entries].
  List<TopicActivitySummary> topicSummaries(List<LearningDecision> entries) {
    final Map<String, List<LearningDecision>> grouped = {};
    for (final entry in entries) {
      grouped.putIfAbsent(entry.topicTitle, () => []).add(entry);
    }

    final summaries = grouped.entries.map((pair) {
      final items = pair.value;
      final correct = items.where((item) => item.isCorrect).length;
      return TopicActivitySummary(
        topicTitle: pair.key,
        itemType: items.first.itemType,
        attempts: items.length,
        correctCount: correct,
      );
    }).toList();

    summaries.sort((a, b) => b.attempts.compareTo(a.attempts));
    return summaries;
  }

  Future<void> _loadProgressForUser(String userId) async {
    _preferences = await _storage.loadPreferences(userId: userId);
    _decisions = await _storage.loadDecisions(userId: userId);
    _quizResults = await _storage.loadQuizResults(userId: userId);
    _writingEntries = await _storage.loadWritingEntries(userId: userId);
    _savedVocabularyIds = await _storage.loadSavedVocabularyIds(userId: userId);
    _dailyChallengeProgress =
        await _storage.loadDailyChallengeProgress(userId: userId);
    _quickSelectedOptionIndex = null;
    _quickChallengeSaved = false;
  }

  void _resetInMemoryProgress() {
    _decisions = [];
    _quizResults = [];
    _writingEntries = [];
    _savedVocabularyIds = {};
    _dailyChallengeProgress = null;
    _quickSelectedOptionIndex = null;
    _quickChallengeSaved = false;
  }

  Future<void> initialize() async {
    _accounts = await _storage.loadAccounts();

    final session = await _storage.loadSession();
    final now = _clock();
    if (session != null && !session.isExpiredAt(now)) {
      for (final account in _accounts) {
        if (account.id == session.userId &&
            account.email.toLowerCase() == session.email.toLowerCase()) {
          _currentUser = account;
          _activeSession = session;
          break;
        }
      }
    } else if (session != null) {
      // Clear expired session token automatically.
      await _storage.saveSession(null);
      _authStatusMessage = 'Your previous session expired. Please sign in again.';
    }

    await _loadProgressForUser(activeStorageUserId);
    _initialized = true;
    notifyListeners();
  }

  /// Registers a new offline account using salted PBKDF2-HMAC-SHA256.
  Future<AuthActionResult> registerUser({
    required String name,
    required String email,
    required String password,
  }) async {
    final cleanName = name.trim();
    final cleanEmail = email.trim().toLowerCase();

    if (cleanName.length < 2) {
      return const AuthActionResult(
        success: false,
        errorMessage: 'Please enter your full name (at least 2 characters).',
      );
    }
    if (!isValidEmail(cleanEmail)) {
      return const AuthActionResult(
        success: false,
        errorMessage: 'Please enter a valid email address.',
      );
    }
    if (password.length < 6) {
      return const AuthActionResult(
        success: false,
        errorMessage: 'Password must be at least 6 characters long.',
      );
    }

    final duplicate = _accounts.any(
      (account) => account.email.toLowerCase() == cleanEmail,
    );
    if (duplicate) {
      return const AuthActionResult(
        success: false,
        errorMessage:
            'An account with this email already exists. Try signing in instead.',
      );
    }

    final now = _clock();
    final salt = PasswordSecurity.generateRandomToken(byteLength: 16);
    final digest = PasswordSecurity.deriveKey(
      password: password,
      salt: salt,
    );
    final account = UserAccount(
      id: 'usr-${now.microsecondsSinceEpoch}',
      name: cleanName,
      email: cleanEmail,
      salt: salt,
      iterations: PasswordSecurity.defaultIterations,
      passwordDigest: digest,
      createdAtIso: now.toIso8601String(),
    );

    final session = _createSessionFor(account, now);
    _accounts = [account, ..._accounts];
    _currentUser = account;
    _activeSession = session;
    _guestModeActive = false;
    _authStatusMessage = null;
    await _loadProgressForUser(account.id);
    notifyListeners();

    await _storage.saveAccounts(_accounts);
    await _storage.saveSession(session);
    await _syncSafe(() => _apiClient?.register(
          name: cleanName,
          email: cleanEmail,
          password: password,
        ));
    return const AuthActionResult(success: true);
  }

  /// Signs in with constant-time PBKDF2 verification and brute-force lockout.
  Future<AuthActionResult> signIn({
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    if (!isValidEmail(cleanEmail) || password.isEmpty) {
      return const AuthActionResult(
        success: false,
        errorMessage: 'Enter a valid email and password.',
      );
    }

    final index = _accounts.indexWhere(
      (account) => account.email.toLowerCase() == cleanEmail,
    );

    if (index == -1) {
      // Perform constant-work dummy derivation to avoid timing differences.
      PasswordSecurity.deriveKey(
        password: password,
        salt: 'grammora-dummy-salt',
      );
      return const AuthActionResult(
        success: false,
        errorMessage: 'Invalid email or password.',
      );
    }

    final now = _clock();
    var account = _accounts[index];
    if (account.isLockedAt(now)) {
      final remaining = account.remainingLockSeconds(now);
      return AuthActionResult(
        success: false,
        isLockedOut: true,
        errorMessage:
            'Too many failed attempts. Try again in $remaining seconds.',
      );
    }

    final valid = account.verifyPassword(password);
    if (!valid) {
      final nextFailures = account.failedAttempts + 1;
      final shouldLock = nextFailures >= maxFailedAttempts;
      final updated = account.copyWith(
        failedAttempts: shouldLock ? 0 : nextFailures,
        lockedUntilIso: shouldLock
            ? now.add(lockoutDuration).toIso8601String()
            : null,
      );
      _accounts = List<UserAccount>.from(_accounts)..[index] = updated;
      await _storage.saveAccounts(_accounts);

      if (shouldLock) {
        return AuthActionResult(
          success: false,
          isLockedOut: true,
          errorMessage:
              'Account temporarily locked for ${lockoutDuration.inSeconds} seconds due to repeated failed attempts.',
        );
      }
      final left = maxFailedAttempts - nextFailures;
      return AuthActionResult(
        success: false,
        errorMessage:
            'Invalid email or password. $left ${left == 1 ? 'attempt' : 'attempts'} remaining.',
      );
    }

    // Successful login: reset failure counter and issue fresh session token.
    account = account.copyWith(failedAttempts: 0, clearLock: true);
    _accounts = List<UserAccount>.from(_accounts)..[index] = account;
    final session = _createSessionFor(account, now);

    _currentUser = account;
    _activeSession = session;
    _guestModeActive = false;
    _authStatusMessage = null;
    await _loadProgressForUser(account.id);
    notifyListeners();

    await _storage.saveAccounts(_accounts);
    await _storage.saveSession(session);
    await _syncSafe(() => _apiClient?.login(
          email: cleanEmail,
          password: password,
        ));
    return const AuthActionResult(success: true);
  }

  AuthSession _createSessionFor(UserAccount account, DateTime now) {
    return AuthSession(
      token: PasswordSecurity.generateRandomToken(byteLength: 32),
      userId: account.id,
      email: account.email,
      issuedAtIso: now.toIso8601String(),
      expiresAtIso: now.add(sessionDuration).toIso8601String(),
    );
  }

  void continueAsGuest() {
    _guestModeActive = true;
    _authStatusMessage = null;
    notifyListeners();
    _loadProgressForUser('guest').then((_) => notifyListeners());
  }

  void openRegistrationFromGuest() {
    _guestModeActive = false;
    _authStatusMessage = null;
    notifyListeners();
  }

  void clearAuthStatusMessage() {
    if (_authStatusMessage == null) return;
    _authStatusMessage = null;
    notifyListeners();
  }

  /// Securely logs out, revoking the persisted session token and resetting UI tab.
  Future<void> signOut() async {
    _currentUser = null;
    _activeSession = null;
    _guestModeActive = false;
    _selectedTabIndex = 0;
    _authStatusMessage = 'You have been logged out securely.';
    _resetInMemoryProgress();
    notifyListeners();
    await _storage.saveSession(null);
    await _syncSafe(() => _apiClient?.logout());
  }

  Future<void> _syncSafe(Future<Object?>? Function() action) async {
    if (_apiClient == null) return;
    try {
      await action();
    } catch (_) {
      // Offline-first: local storage remains authoritative when backend is unreachable.
    }
  }

  static bool isValidEmail(String email) {
    final emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    return emailPattern.hasMatch(email.trim());
  }

  void selectTab(int index) {
    if (index == _selectedTabIndex) return;
    _selectedTabIndex = index;
    notifyListeners();
  }

  Future<void> toggleThemeMode() async {
    final nextMode = _preferences.themeMode == ThemeMode.dark
        ? ThemeMode.light
        : ThemeMode.dark;
    _preferences = _preferences.copyWith(themeMode: nextMode);
    notifyListeners();
    await _storage.savePreferences(_preferences, userId: activeStorageUserId);
    await _syncSafe(
      () => _apiClient?.updatePreferences(themeMode: nextMode.name),
    );
  }

  /// Updates and persists the user's daily learning target (e.g., 3, 5, or 10).
  Future<void> updateDailyGoal(int goal) async {
    if (goal <= 0 || goal == _preferences.dailyGoal) return;
    _preferences = _preferences.copyWith(dailyGoal: goal);
    notifyListeners();
    await _storage.savePreferences(_preferences, userId: activeStorageUserId);
    await _syncSafe(() => _apiClient?.updatePreferences(dailyGoal: goal));
  }

  Future<void> answerQuickQuestion(int optionIndex) async {
    _quickSelectedOptionIndex = optionIndex;
    final question = dailyQuickQuestion;
    if (!_quickChallengeSaved) {
      _quickChallengeSaved = true;
      await recordGrammarDecision(
        question: question,
        selectedOptionIndex: optionIndex,
      );
    } else {
      notifyListeners();
    }
  }

  void nextQuickQuestion() {
    _quickQuestionIndex = (_quickQuestionIndex + 1) % questions.length;
    _quickSelectedOptionIndex = null;
    _quickChallengeSaved = false;
    notifyListeners();
  }

  Future<LearningDecision> recordGrammarDecision({
    required GrammarQuestion question,
    required int selectedOptionIndex,
    String userNote = '',
  }) async {
    final now = _clock();
    final decision = LearningDecision(
      id: '${question.id}-${now.microsecondsSinceEpoch}',
      itemId: question.id,
      itemType: DecisionItemType.grammar,
      topicTitle: question.topicTitle,
      promptSummary: question.sentenceWithBlank,
      selectedChoice: question.options[selectedOptionIndex],
      correctChoice: question.correctChoice,
      isCorrect: selectedOptionIndex == question.correctIndex,
      explanation: question.ruleExplanation,
      timestampIso: now.toIso8601String(),
      userNote: userNote,
    );
    _decisions = [decision, ..._decisions];
    notifyListeners();
    await _storage.saveDecisions(_decisions, userId: activeStorageUserId);
    await _syncSafe(() => _apiClient?.pushDecision(decision));
    return decision;
  }

  Future<LearningDecision> recordCommunicationDecision({
    required CommunicationScenario scenario,
    required int selectedChoiceIndex,
    String userNote = '',
  }) async {
    final now = _clock();
    final chosen = scenario.choices[selectedChoiceIndex];
    final decision = LearningDecision(
      id: '${scenario.id}-${now.microsecondsSinceEpoch}',
      itemId: scenario.id,
      itemType: DecisionItemType.communication,
      topicTitle: scenario.title,
      promptSummary: scenario.situation,
      selectedChoice: chosen.text,
      correctChoice: scenario.bestChoice.text,
      isCorrect: selectedChoiceIndex == scenario.bestChoiceIndex,
      explanation: chosen.feedback,
      timestampIso: now.toIso8601String(),
      userNote: userNote,
    );
    _decisions = [decision, ..._decisions];
    notifyListeners();
    await _storage.saveDecisions(_decisions, userId: activeStorageUserId);
    await _syncSafe(() => _apiClient?.pushDecision(decision));
    return decision;
  }

  /// Logs a synonym or antonym practice selection to the offline journal.
  Future<LearningDecision> recordVocabularyDecision({
    required WordPairChallenge challenge,
    required int selectedOptionIndex,
    String userNote = '',
  }) async {
    final now = _clock();
    final decision = LearningDecision(
      id: '${challenge.id}-${now.microsecondsSinceEpoch}',
      itemId: challenge.id,
      itemType: DecisionItemType.vocabulary,
      topicTitle: '${challenge.relationType.label}s: ${challenge.targetWord}',
      promptSummary: challenge.contextSentence,
      selectedChoice: challenge.options[selectedOptionIndex],
      correctChoice: challenge.correctChoice,
      isCorrect: selectedOptionIndex == challenge.correctIndex,
      explanation: challenge.explanation,
      timestampIso: now.toIso8601String(),
      userNote: userNote,
    );
    _decisions = [decision, ..._decisions];
    notifyListeners();
    await _storage.saveDecisions(_decisions, userId: activeStorageUserId);
    await _syncSafe(() => _apiClient?.pushDecision(decision));
    return decision;
  }

  Future<void> toggleBookmark(String decisionId) async {
    _decisions = _decisions.map((item) {
      if (item.id != decisionId) return item;
      return item.copyWith(bookmarked: !item.bookmarked);
    }).toList();
    notifyListeners();
    await _storage.saveDecisions(_decisions, userId: activeStorageUserId);
    await _syncSafe(() => _apiClient?.toggleDecisionBookmark(decisionId));
  }

  Future<void> toggleSavedVocabulary(String wordId) async {
    final updated = Set<String>.from(_savedVocabularyIds);
    if (!updated.add(wordId)) {
      updated.remove(wordId);
    }
    _savedVocabularyIds = updated;
    notifyListeners();
    await _storage.saveSavedVocabularyIds(
      _savedVocabularyIds,
      userId: activeStorageUserId,
    );
    await _syncSafe(() => _apiClient?.toggleVocabularyBookmark(wordId));
  }

  Future<QuizResult> recordQuizResult({
    required String quizTitle,
    required int correctCount,
    required int totalCount,
    required int durationSeconds,
    bool timed = false,
  }) async {
    final now = _clock();
    final result = QuizResult(
      id: 'quiz-${now.microsecondsSinceEpoch}',
      quizTitle: quizTitle,
      correctCount: correctCount,
      totalCount: totalCount,
      durationSeconds: durationSeconds,
      timed: timed,
      timestampIso: now.toIso8601String(),
    );
    _quizResults = [result, ..._quizResults];
    notifyListeners();
    await _storage.saveQuizResults(_quizResults, userId: activeStorageUserId);
    await _syncSafe(() => _apiClient?.pushQuizResult(result));
    return result;
  }

  /// Logs a sentence-formation check to the Learning Journal & Activity Dashboard.
  Future<LearningDecision> recordSentenceFormationDecision({
    required SentenceBuilderPrompt prompt,
    required String builtSentence,
    required bool isCorrect,
  }) async {
    final now = _clock();
    final decision = LearningDecision(
      id: '${prompt.id}-${now.microsecondsSinceEpoch}',
      itemId: prompt.id,
      itemType: DecisionItemType.writing,
      topicTitle: prompt.title,
      promptSummary: prompt.instruction,
      selectedChoice: builtSentence,
      correctChoice: prompt.expectedSentence,
      isCorrect: isCorrect,
      explanation: prompt.explanation,
      timestampIso: now.toIso8601String(),
    );
    _decisions = [decision, ..._decisions];
    notifyListeners();
    await _storage.saveDecisions(_decisions, userId: activeStorageUserId);
    await _syncSafe(() => _apiClient?.pushDecision(decision));
    return decision;
  }

  /// Saves a completed writing activity entry and logs it in the Learning Journal.
  Future<WritingEntry> saveWritingSubmission({
    required WritingActivityPrompt prompt,
    required String responseText,
  }) async {
    final cleanText = responseText.trim();
    final words = cleanText
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .length;
    final now = _clock();
    final entry = WritingEntry(
      id: '${prompt.id}-${now.microsecondsSinceEpoch}',
      promptId: prompt.id,
      title: prompt.title,
      responseText: cleanText,
      wordCount: words,
      timestampIso: now.toIso8601String(),
    );
    final decision = LearningDecision(
      id: 'dec-${prompt.id}-${now.microsecondsSinceEpoch}',
      itemId: prompt.id,
      itemType: DecisionItemType.writing,
      topicTitle: prompt.title,
      promptSummary: prompt.prompt,
      selectedChoice: cleanText,
      correctChoice: prompt.sampleResponse,
      isCorrect: true,
      explanation: prompt.focusTip,
      timestampIso: now.toIso8601String(),
    );
    _writingEntries = [entry, ..._writingEntries];
    _decisions = [decision, ..._decisions];
    notifyListeners();
    await _storage.saveWritingEntries(
      _writingEntries,
      userId: activeStorageUserId,
    );
    await _storage.saveDecisions(_decisions, userId: activeStorageUserId);
    await _syncSafe(() => _apiClient?.pushWritingEntry(entry));
    await _syncSafe(() => _apiClient?.pushDecision(decision));
    return entry;
  }

  /// Records a daily grammar challenge answer and updates today's progress.
  Future<LearningDecision> recordDailyChallengeAnswer({
    required GrammarQuestion question,
    required int selectedOptionIndex,
  }) async {
    final decision = await recordGrammarDecision(
      question: question,
      selectedOptionIndex: selectedOptionIndex,
    );

    final current = todayChallengeProgress;
    if (!current.completedQuestionIds.contains(question.id)) {
      final updatedIds = List<String>.from(current.completedQuestionIds)
        ..add(question.id);
      final updatedCorrect =
          current.correctCount + (decision.isCorrect ? 1 : 0);
      _dailyChallengeProgress = DailyChallengeProgress(
        dateKey: current.dateKey,
        completedQuestionIds: updatedIds,
        correctCount: updatedCorrect,
      );
      notifyListeners();
      await _storage.saveDailyChallengeProgress(
        _dailyChallengeProgress!,
        userId: activeStorageUserId,
      );
    }

    return decision;
  }
}

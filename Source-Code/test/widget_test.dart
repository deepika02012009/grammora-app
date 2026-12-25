import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:grammora/data/communication_scenarios.dart';
import 'package:grammora/data/grammar_curriculum.dart';
import 'package:grammora/data/vocabulary_bank.dart';
import 'package:grammora/data/writing_activities.dart';
import 'package:grammora/main.dart';
import 'package:grammora/services/api_client.dart';
import 'package:grammora/services/api_transport.dart';
import 'package:grammora/services/local_storage_service.dart';
import 'package:grammora/services/password_security.dart';
import 'package:grammora/state/grammora_controller.dart';

Future<GrammoraController> _createInitializedController({
  bool asGuest = false,
  LocalStorageService? storage,
  DateTime Function()? clock,
}) async {
  final svc = storage ?? LocalStorageService(InMemoryStorageBackend());
  final controller = GrammoraController(
    storage: svc,
    clock: clock ?? () => DateTime(2026, 12, 25, 21, 40),
  );
  await controller.initialize();
  if (asGuest) {
    controller.continueAsGuest();
  }
  return controller;
}

void main() {
  test('PasswordSecurity uses unique random salts and constant-time verify', () {
    final saltA = PasswordSecurity.generateRandomToken(byteLength: 16);
    final saltB = PasswordSecurity.generateRandomToken(byteLength: 16);
    expect(saltA, isNot(equals(saltB)));

    final digestA = PasswordSecurity.deriveKey(
      password: 'SecretPassword1!',
      salt: saltA,
      iterations: 500,
    );
    final digestB = PasswordSecurity.deriveKey(
      password: 'SecretPassword1!',
      salt: saltB,
      iterations: 500,
    );
    expect(digestA, isNot(equals(digestB)));

    expect(
      PasswordSecurity.verifyPassword(
        password: 'SecretPassword1!',
        salt: saltA,
        iterations: 500,
        expectedDigest: digestA,
      ),
      isTrue,
    );
    expect(
      PasswordSecurity.verifyPassword(
        password: 'WrongPassword1!',
        salt: saltA,
        iterations: 500,
        expectedDigest: digestA,
      ),
      isFalse,
    );
  });

  test('Login enforces lockout after 5 failures and resets after expiry', () async {
    var now = DateTime(2026, 12, 25, 21, 40, 0);
    final storage = LocalStorageService(InMemoryStorageBackend());
    final controller = await _createInitializedController(
      storage: storage,
      clock: () => now,
    );

    final reg = await controller.registerUser(
      name: 'Aarav Sharma',
      email: 'aarav@example.com',
      password: 'StrongPassword9!',
    );
    expect(reg.success, isTrue);
    await controller.signOut();
    expect(controller.activeSession, isNull);

    for (var attempt = 1; attempt <= 4; attempt++) {
      final fail = await controller.signIn(
        email: 'aarav@example.com',
        password: 'WrongPassword',
      );
      expect(fail.success, isFalse);
      expect(fail.isLockedOut, isFalse);
    }

    final locked = await controller.signIn(
      email: 'aarav@example.com',
      password: 'WrongPassword',
    );
    expect(locked.success, isFalse);
    expect(locked.isLockedOut, isTrue);

    // Even the correct password is blocked during lockout window.
    final blockedDuringLock = await controller.signIn(
      email: 'aarav@example.com',
      password: 'StrongPassword9!',
    );
    expect(blockedDuringLock.success, isFalse);
    expect(blockedDuringLock.isLockedOut, isTrue);

    // Advance past 30s lockout -> login succeeds with fresh session token.
    now = now.add(const Duration(seconds: 31));
    final recovered = await controller.signIn(
      email: 'aarav@example.com',
      password: 'StrongPassword9!',
    );
    expect(recovered.success, isTrue);
    expect(controller.isSignedIn, isTrue);
    expect(controller.activeSession?.token, isNotEmpty);
  });

  testWidgets('Registration -> Home -> Confirmed Logout -> Secure Re-Login',
      (tester) async {
    final controller = await _createInitializedController();

    await tester.pumpWidget(GrammoraApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('reg-name')),
      'Aarav Sharma',
    );
    await tester.enterText(
      find.byKey(const ValueKey('reg-email')),
      'aarav@example.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('reg-password')),
      'Grammora99!',
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('reg-submit')));
    await tester.pumpAndSettle();

    expect(controller.isSignedIn, isTrue);
    expect(find.text('Continue Practice'), findsOneWidget);

    // Open account sheet and trigger confirmed logout.
    await tester.tap(find.text('AS'));
    await tester.pumpAndSettle();
    expect(find.text('Active session • Salted PBKDF2-SHA256'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('account-logout-btn')));
    await tester.pumpAndSettle();
    expect(find.text('Log out of Grammora?'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('confirm-logout-btn')));
    await tester.pumpAndSettle();

    expect(controller.isSignedIn, isFalse);
    expect(controller.activeSession, isNull);
    expect(find.text('You have been logged out securely.'), findsOneWidget);
    expect(find.text('Welcome back'), findsOneWidget);

    // Log back in securely.
    await tester.enterText(
      find.byKey(const ValueKey('reg-email')),
      'aarav@example.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('reg-password')),
      'Grammora99!',
    );
    await tester.tap(find.byKey(const ValueKey('reg-submit')));
    await tester.pumpAndSettle();

    expect(controller.isSignedIn, isTrue);
    expect(find.text('Continue Practice'), findsOneWidget);
  });

  testWidgets('Home screen renders core Grammora sections', (tester) async {
    final controller = await _createInitializedController(asGuest: true);

    await tester.pumpWidget(GrammoraApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('Grammora'), findsOneWidget);
    expect(find.text('Continue Practice'), findsOneWidget);
    expect(find.text('Choose Your Focus'), findsOneWidget);
    expect(find.text('Grammar Mastery'), findsOneWidget);
    expect(find.text('Communication Lab'), findsOneWidget);
    expect(find.text('Quick Informed Choice'), findsOneWidget);
    expect(find.text('Skill Progress'), findsOneWidget);
    expect(find.text('Recent Learning Decisions'), findsOneWidget);
  });

  testWidgets('Answering Quick Informed Choice logs decision and updates UI',
      (tester) async {
    final controller = await _createInitializedController(asGuest: true);

    await tester.pumpWidget(GrammoraApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('0/5'), findsOneWidget);

    await tester.tap(find.text(controller.dailyQuickQuestion.correctChoice));
    await tester.pumpAndSettle();

    expect(find.text('Great decision — saved to your Journal'), findsOneWidget);
    expect(find.text('1/5'), findsOneWidget);
    expect(controller.decisions.length, 1);
    expect(controller.decisions.first.isCorrect, isTrue);
  });

  testWidgets('Theme toggle and bottom navigation tabs work', (tester) async {
    final controller = await _createInitializedController(asGuest: true);

    await tester.pumpWidget(GrammoraApp(controller: controller));
    await tester.pumpAndSettle();

    expect(controller.themeMode, ThemeMode.light);
    await tester.tap(find.byTooltip('Switch to dark mode'));
    await tester.pumpAndSettle();
    expect(controller.themeMode, ThemeMode.dark);

    await tester.tap(find.text('Speak'));
    await tester.pumpAndSettle();
    expect(find.text('Communication Lab'), findsAtLeastNWidgets(1));

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Activity'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Learning Activity'), findsOneWidget);

    await tester.tap(find.text('Journal'));
    await tester.pumpAndSettle();
    expect(find.text('Learning Journal'), findsOneWidget);
  });

  test('Activity analytics filter by period and build 7-day buckets', () async {
    var now = DateTime(2026, 12, 25, 21, 45);
    final controller = await _createInitializedController(
      asGuest: true,
      clock: () => now,
    );

    // Record a grammar activity today.
    await controller.recordGrammarDecision(
      question: controller.questions.first,
      selectedOptionIndex: controller.questions.first.correctIndex,
    );

    // Record a communication activity 10 days earlier.
    now = DateTime(2026, 12, 15, 10, 0);
    await controller.recordCommunicationDecision(
      scenario: controller.scenarios.first,
      selectedChoiceIndex: 0,
    );

    now = DateTime(2026, 12, 25, 21, 45);
    final sevenDays = controller.decisionsForPeriod(ActivityPeriod.sevenDays);
    final thirtyDays = controller.decisionsForPeriod(ActivityPeriod.thirtyDays);
    final allTime = controller.decisionsForPeriod(ActivityPeriod.allTime);

    expect(sevenDays.length, 1);
    expect(thirtyDays.length, 2);
    expect(allTime.length, 2);
    expect(controller.accuracyForDecisions(sevenDays), 100);
    expect(controller.accuracyForDecisions(allTime), 50);

    final buckets = controller.lastSevenDaysActivity();
    expect(buckets.length, 7);
    expect(buckets.last.isToday, isTrue);
    expect(buckets.last.grammarCount, 1);
    expect(buckets.last.communicationCount, 0);
  });

  testWidgets('Activity Dashboard displays live Grammar & Communication stats',
      (tester) async {
    final controller = await _createInitializedController(asGuest: true);
    await controller.recordGrammarDecision(
      question: controller.questions.first,
      selectedOptionIndex: controller.questions.first.correctIndex,
    );
    await controller.recordCommunicationDecision(
      scenario: controller.scenarios.first,
      selectedChoiceIndex: controller.scenarios.first.bestChoiceIndex,
    );

    await tester.pumpWidget(GrammoraApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Activity'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Learning Activity'), findsOneWidget);
    expect(find.text('Total Activities'), findsOneWidget);
    expect(find.text('Accuracy Rate'), findsOneWidget);
    expect(find.text('7-Day Learning Activity'), findsOneWidget);
    expect(find.text('Practice Balance'), findsOneWidget);
    expect(find.text('Topic Breakdown'), findsOneWidget);
    expect(find.text('Activity Timeline'), findsOneWidget);
    expect(find.text('100%'), findsAtLeastNWidgets(1));
  });

  test('All 13 grammar topics include rules, hints, and multiple questions', () {
    final topics = GrammarCurriculum.topics;
    expect(topics.length, 13);
    expect(GrammarCurriculum.questions.length, 26);

    final categories = topics.map((t) => t.category).toSet();
    expect(
      categories,
      containsAll(['Nouns', 'Pronouns', 'Verbs', 'Verb Tenses', 'Adjectives']),
    );

    for (final topic in topics) {
      expect(topic.rules.length, greaterThanOrEqualTo(2));
      for (final rule in topic.rules) {
        expect(rule.heading, isNotEmpty);
        expect(rule.explanation, isNotEmpty);
        expect(rule.correctExample, isNotEmpty);
        expect(rule.incorrectExample, isNotEmpty);
        expect(rule.quickTip, isNotEmpty);
      }
      final topicQuestions = GrammarCurriculum.questions
          .where((q) => q.topicId == topic.id)
          .toList();
      expect(topicQuestions.length, greaterThanOrEqualTo(2));
      for (final q in topicQuestions) {
        expect(q.options.length, 4);
        expect(q.hint, isNotEmpty);
      }
    }
  });

  testWidgets(
      'Grammar Hub opens LessonDetailScreen and completes interactive practice',
      (tester) async {
    final controller = await _createInitializedController(asGuest: true);

    await tester.pumpWidget(GrammoraApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Grammar'),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text(
        '13 topics with simple explanations, examples, and quick tips.',
      ),
      findsOneWidget,
    );

    // Filter by Adjectives category chip.
    await tester.tap(find.widgetWithText(ChoiceChip, 'Adjectives'));
    await tester.pumpAndSettle();

    expect(
      find.text('Adjectives: Comparisons & -ed / -ing'),
      findsOneWidget,
    );
    expect(find.text('Pronouns: Subject, Object & Possessive'), findsNothing);

    await tester.tap(find.text('Adjectives: Comparisons & -ed / -ing'));
    await tester.pumpAndSettle();

    expect(find.text('Simple Explanations & Examples'), findsOneWidget);
    expect(
      find.text('Use -er or "more", never both together'),
      findsOneWidget,
    );

    // Toggle common mistake comparison interactively.
    await tester.tap(find.text('Compare Common Mistake').first);
    await tester.pumpAndSettle();
    expect(
      find.text('This checklist is more clearer than the old one.'),
      findsOneWidget,
    );

    // Launch the 2-question interactive practice lesson.
    final startPracticeBtn =
        find.byKey(const ValueKey('start-lesson-practice-btn'));
    await tester.scrollUntilVisible(startPracticeBtn, 200);
    await tester.tap(startPracticeBtn);
    await tester.pumpAndSettle();

    expect(find.text('Question 1 of 2'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('quiz-hint-toggle')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Hint:'), findsOneWidget);

    await tester.tap(find.text('encouraged'));
    await tester.pumpAndSettle();

    final checkBtn = find.byKey(const ValueKey('quiz-check-btn'));
    await tester.scrollUntilVisible(checkBtn, 150);
    await tester.tap(checkBtn);
    await tester.pumpAndSettle();

    expect(find.text('Correct! Decision saved.'), findsOneWidget);
    expect(find.text('Score: 1/1'), findsOneWidget);

    final nextBtn = find.byKey(const ValueKey('quiz-next-btn'));
    await tester.scrollUntilVisible(nextBtn, 150);
    await tester.tap(nextBtn);
    await tester.pumpAndSettle();

    expect(find.text('Question 2 of 2'), findsOneWidget);
    await tester.tap(find.text('clearer'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(checkBtn, 150);
    await tester.tap(checkBtn);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(nextBtn, 150);
    await tester.tap(nextBtn);
    await tester.pumpAndSettle();

    expect(find.text('Practice Complete'), findsOneWidget);
    expect(
      find.textContaining('You scored 2 out of 2 (100% accuracy).'),
      findsOneWidget,
    );
    expect(controller.decisions.length, 2);
  });

  test('VocabularyBank contains words with meanings, examples, and persistence',
      () async {
    final words = VocabularyBank.words;
    expect(words.length, 12);
    for (final entry in words) {
      expect(entry.word, isNotEmpty);
      expect(entry.meaning, isNotEmpty);
      expect(entry.examples.length, greaterThanOrEqualTo(2));
      expect(entry.synonyms, isNotEmpty);
      expect(entry.antonyms, isNotEmpty);
      expect(entry.usageTip, isNotEmpty);
    }

    expect(VocabularyBank.challenges.length, 6);

    final storage = LocalStorageService(InMemoryStorageBackend());
    final controller = await _createInitializedController(
      asGuest: true,
      storage: storage,
    );
    await controller.toggleSavedVocabulary('vocab-concise');
    expect(controller.isWordSaved('vocab-concise'), isTrue);

    final reloaded = GrammoraController(storage: storage);
    await reloaded.initialize();
    expect(reloaded.isWordSaved('vocab-concise'), isTrue);
  });

  testWidgets('Vocabulary Builder opens from Home, searches, and saves words',
      (tester) async {
    final controller = await _createInitializedController(asGuest: true);

    await tester.pumpWidget(GrammoraApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('home-vocabulary-card')));
    await tester.pumpAndSettle();

    expect(find.text('Vocabulary Builder'), findsOneWidget);
    expect(find.text('Examples'), findsAtLeastNWidgets(1));

    await tester.enterText(
      find.byKey(const ValueKey('vocab-search-field')),
      'wordy',
    );
    await tester.pumpAndSettle();

    expect(find.text('Concise'), findsOneWidget);
    expect(find.text('Antonyms:'), findsOneWidget);
    expect(
      find.text('Giving clear information using few, well-chosen words.'),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Bookmark word').first);
    await tester.pumpAndSettle();
    expect(find.text('Saved (1)'), findsOneWidget);
  });

  testWidgets('Synonyms & Antonyms practice records decisions and updates score',
      (tester) async {
    final controller = await _createInitializedController(asGuest: true);

    await tester.pumpWidget(GrammoraApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('home-vocabulary-card')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Synonyms & Antonyms'));
    await tester.pumpAndSettle();

    expect(find.text('Find the Synonym (Similar)'), findsOneWidget);
    expect(find.text('Target Word: Concise'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'brief'));
    await tester.pumpAndSettle();

    expect(find.text('Spot on! Saved to your Journal.'), findsOneWidget);
    expect(find.text('Score: 1/1'), findsOneWidget);
    expect(controller.decisions.length, 1);
    expect(controller.decisions.first.topicTitle, 'Synonyms: Concise');

    await tester.tap(find.byKey(const ValueKey('vocab-next-challenge')));
    await tester.pumpAndSettle();
    expect(find.text('Find the Antonym (Opposite)'), findsOneWidget);
  });

  test('QuizResult persists and tracks best score per quiz', () async {
    final storage = LocalStorageService(InMemoryStorageBackend());
    final controller = await _createInitializedController(
      asGuest: true,
      storage: storage,
    );

    await controller.recordQuizResult(
      quizTitle: 'Quick 5-Question Quiz',
      correctCount: 4,
      totalCount: 5,
      durationSeconds: 32,
      timed: true,
    );

    expect(controller.quizResults.length, 1);
    expect(controller.bestOverallQuizScore, 80);
    expect(controller.bestQuizAccuracyFor('Quick 5-Question Quiz'), 80);

    final reloaded = GrammoraController(storage: storage);
    await reloaded.initialize();
    expect(reloaded.quizResults.length, 1);
    expect(reloaded.bestOverallQuizScore, 80);
  });

  testWidgets('MCQ Quiz Hub launches quiz, records score, and shows history',
      (tester) async {
    final controller = await _createInitializedController(asGuest: true);

    await tester.pumpWidget(GrammoraApp(controller: controller));
    await tester.pumpAndSettle();

    final quizzesCard = find.byKey(const ValueKey('home-quizzes-card'));
    await tester.scrollUntilVisible(quizzesCard, 200);
    await tester.tap(quizzesCard);
    await tester.pumpAndSettle();

    expect(find.text('Multiple-Choice Quizzes'), findsOneWidget);
    expect(find.text('MCQ Grammar Arena'), findsOneWidget);

    // Launch the Nouns topic 2-question MCQ quiz.
    final nounsTile = find.text('Nouns: Types, Plurals & Possessives');
    await tester.scrollUntilVisible(nounsTile, 250);
    await tester.tap(nounsTile);
    await tester.pumpAndSettle();

    expect(find.text('Question 1 of 2'), findsOneWidget);
    expect(find.text('D'), findsOneWidget); // 4 options A..D

    await tester.tap(find.text('speaker\'s'));
    await tester.pumpAndSettle();

    final checkBtn = find.byKey(const ValueKey('quiz-check-btn'));
    await tester.scrollUntilVisible(checkBtn, 150);
    await tester.tap(checkBtn);
    await tester.pumpAndSettle();

    final nextBtn = find.byKey(const ValueKey('quiz-next-btn'));
    await tester.scrollUntilVisible(nextBtn, 150);
    await tester.tap(nextBtn);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Rohan / Friday'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(checkBtn, 150);
    await tester.tap(checkBtn);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(nextBtn, 150);
    await tester.tap(nextBtn);
    await tester.pumpAndSettle();

    expect(find.text('Practice Complete'), findsOneWidget);
    expect(controller.quizResults.length, 1);
    expect(controller.quizResults.first.accuracyPercent, 100);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    final recentHeader = find.text('Recent Quiz Scores');
    await tester.scrollUntilVisible(recentHeader, 250);
    expect(recentHeader, findsOneWidget);
    expect(find.text('100%'), findsAtLeastNWidgets(1));
  });

  test('All 7 communication lessons include phrase frameworks and dialogue choices',
      () {
    final scenarios = CommunicationScenarios.scenarios;
    expect(scenarios.length, 7);
    for (final scenario in scenarios) {
      expect(scenario.keyPhrases.length, greaterThanOrEqualTo(2));
      expect(scenario.partnerLine, isNotEmpty);
      expect(scenario.choices.length, 3);
      for (final choice in scenario.choices) {
        expect(choice.registerLabel, isNotEmpty);
        expect(choice.feedback, isNotEmpty);
        expect(choice.whyItWorks, isNotEmpty);
      }
    }
  });

  testWidgets(
      'Communication Lab filters lessons and completes ScenarioPracticeScreen',
      (tester) async {
    final controller = await _createInitializedController(asGuest: true);

    await tester.pumpWidget(GrammoraApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Speak'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Communication Lab'), findsOneWidget);
    expect(
      find.text('Start Guided Practice (7 lessons)'),
      findsOneWidget,
    );

    await tester.tap(find.widgetWithText(ChoiceChip, 'Job Interview'));
    await tester.pumpAndSettle();

    expect(find.text('Introducing Yourself in an Interview'), findsOneWidget);
    expect(find.text('Requesting a Timeline Adjustment'), findsNothing);

    await tester.tap(find.text('Introducing Yourself in an Interview'));
    await tester.pumpAndSettle();

    expect(find.text('Useful Phrase Frameworks'), findsOneWidget);

    final bestOption = find.textContaining(
      'three years of experience helping teams improve customer support workflows',
    );
    await tester.scrollUntilVisible(bestOption, 200);
    await tester.tap(bestOption);
    await tester.pumpAndSettle();

    expect(
      find.text('Great communication choice! Saved to your Journal.'),
      findsOneWidget,
    );
    expect(find.text('Structured & Impactful'), findsOneWidget);
    expect(controller.decisions.length, 1);
    expect(
      controller.decisions.first.topicTitle,
      'Introducing Yourself in an Interview',
    );
  });

  test('WritingActivities sentence builders and prompts are valid and persist',
      () async {
    expect(WritingActivities.sentenceBuilders.length, 6);
    expect(WritingActivities.writingPrompts.length, 5);

    for (final sb in WritingActivities.sentenceBuilders) {
      final expectedWords = sb.expectedSentence.split(' ')..sort();
      final scrambledWords = List<String>.from(sb.scrambledTokens)..sort();
      expect(scrambledWords, equals(expectedWords));
      expect(sb.hint, isNotEmpty);
      expect(sb.explanation, isNotEmpty);
    }

    final storage = LocalStorageService(InMemoryStorageBackend());
    final controller = await _createInitializedController(
      asGuest: true,
      storage: storage,
    );
    await controller.saveWritingSubmission(
      prompt: WritingActivities.writingPrompts.first,
      responseText: 'Hi Priya, could you review the report today?',
    );
    expect(controller.writingEntries.length, 1);

    final reloaded = GrammoraController(storage: storage);
    await reloaded.initialize();
    expect(reloaded.writingEntries.length, 1);
    expect(reloaded.writingEntries.first.wordCount, 8);
  });

  testWidgets('Sentence & Writing Lab builds sentence and saves writing entry',
      (tester) async {
    final controller = await _createInitializedController(asGuest: true);

    await tester.pumpWidget(GrammoraApp(controller: controller));
    await tester.pumpAndSettle();

    final writingCard = find.byKey(const ValueKey('home-writing-card'));
    await tester.scrollUntilVisible(writingCard, 200);
    await tester.tap(writingCard);
    await tester.pumpAndSettle();

    expect(find.text('Sentence & Writing Lab'), findsOneWidget);
    expect(find.text('Polite Request Word Order'), findsOneWidget);

    // Tap tokens in order: "Would you mind reviewing the draft?"
    for (final idx in [3, 1, 0, 4, 2, 5]) {
      final token = find.byKey(ValueKey('sb-token-$idx'));
      await tester.scrollUntilVisible(token, 120);
      await tester.tap(token);
      await tester.pumpAndSettle();
    }

    final checkBtn = find.byKey(const ValueKey('sb-check-btn'));
    await tester.scrollUntilVisible(checkBtn, 150);
    await tester.tap(checkBtn);
    await tester.pumpAndSettle();

    expect(
      find.text('Well structured! Saved to your Journal.'),
      findsOneWidget,
    );
    expect(controller.decisions.length, 1);
    expect(controller.decisions.first.isCorrect, isTrue);

    // Switch to Writing Practice tab and save a response.
    final writingTab = find.text('Writing Practice');
    await tester.scrollUntilVisible(writingTab, -200);
    await tester.tap(writingTab);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('writing-response-field')),
      'Hi Meera, could you review the updated schedule before noon?',
    );
    await tester.pumpAndSettle();

    final saveBtn = find.byKey(const ValueKey('writing-save-btn'));
    await tester.scrollUntilVisible(saveBtn, 200);
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();

    expect(
      find.text('Saved to My Writing Entries & Learning Journal!'),
      findsOneWidget,
    );
    expect(controller.writingEntries.length, 1);
    expect(find.text('My Writing Entries'), findsOneWidget);
  });

  test('Daily Grammar Challenge selects 5 topics, persists, and resets next day',
      () async {
    var now = DateTime(2026, 12, 25, 23, 15);
    final storage = LocalStorageService(InMemoryStorageBackend());
    final controller = await _createInitializedController(
      asGuest: true,
      storage: storage,
      clock: () => now,
    );

    final dayOneQuestions = controller.dailyChallengeQuestions;
    expect(dayOneQuestions.length, 5);
    expect(dayOneQuestions.map((q) => q.topicId).toSet().length, 5);
    expect(controller.dailyGrammarTip.heading, isNotEmpty);
    expect(controller.bonusChallengeQuestions.length, 5);

    await controller.updateDailyGoal(10);
    expect(controller.dailyGoal, 10);

    await controller.recordDailyChallengeAnswer(
      question: dayOneQuestions.first,
      selectedOptionIndex: dayOneQuestions.first.correctIndex,
    );
    expect(controller.dailyChallengeCompletedCount, 1);
    expect(controller.dailyChallengeCorrectCount, 1);

    // Reload same day -> progress and daily goal persist.
    final sameDayReload = GrammoraController(
      storage: storage,
      clock: () => now,
    );
    await sameDayReload.initialize();
    expect(sameDayReload.dailyChallengeCompletedCount, 1);
    expect(sameDayReload.dailyGoal, 10);

    // Next day -> progress resets cleanly for the new date key.
    now = DateTime(2026, 12, 26, 8, 0);
    final nextDayController = GrammoraController(
      storage: storage,
      clock: () => now,
    );
    await nextDayController.initialize();
    expect(nextDayController.dailyChallengeCompletedCount, 0);
    expect(nextDayController.dailyChallengeQuestions.length, 5);
  });

  testWidgets('Daily Grammar Challenge completes all 5 questions from Home',
      (tester) async {
    final controller = await _createInitializedController(asGuest: true);

    await tester.pumpWidget(GrammoraApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('0/5 completed today • Fresh 5-topic sprint'), findsOneWidget);

    final dcCard = find.byKey(const ValueKey('home-daily-challenge-card'));
    await tester.scrollUntilVisible(dcCard, 150);
    await tester.tap(dcCard);
    await tester.pumpAndSettle();

    expect(find.text('Daily Grammar Challenge'), findsOneWidget);
    expect(find.text('5-Question Grammar Challenge'), findsOneWidget);
    expect(find.text('Weekly Habit Strip'), findsOneWidget);
    expect(find.text('Today\'s Grammar Tip'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('daily-goal-10')));
    await tester.pumpAndSettle();
    expect(controller.dailyGoal, 10);

    for (final q in controller.dailyChallengeQuestions) {
      final optFinder = find.byKey(ValueKey('dc-${q.id}-opt-${q.correctIndex}'));
      await tester.scrollUntilVisible(optFinder, 180);
      await tester.tap(optFinder);
      await tester.pumpAndSettle();
    }

    await tester.scrollUntilVisible(
      find.text('Daily Challenge Complete!'),
      -200,
    );
    expect(find.text('Daily Challenge Complete!'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('daily-bonus-sprint-btn')),
      findsOneWidget,
    );
    expect(controller.isDailyChallengeComplete, isTrue);
    expect(controller.dailyChallengeCorrectCount, 5);
  });

  test('Individual user progress is isolated per account and computes snapshot',
      () async {
    var now = DateTime(2026, 12, 25, 23, 25);
    final storage = LocalStorageService(InMemoryStorageBackend());
    final controller = await _createInitializedController(
      storage: storage,
      clock: () => now,
    );

    // User A registers and completes grammar, vocab, writing, and quiz items.
    await controller.registerUser(
      name: 'Aarav Sharma',
      email: 'aarav@example.com',
      password: 'PasswordA1!',
    );
    await controller.recordGrammarDecision(
      question: controller.questions.first,
      selectedOptionIndex: controller.questions.first.correctIndex,
    );
    await controller.toggleSavedVocabulary('vocab-clarify');
    await controller.saveWritingSubmission(
      prompt: controller.writingPrompts.first,
      responseText: 'Hi Priya, could you share the slides today?',
    );
    await controller.recordQuizResult(
      quizTitle: 'Quick 5-Question Quiz',
      correctCount: 5,
      totalCount: 5,
      durationSeconds: 20,
    );

    final aaravSnapshot = controller.userProgressSnapshot;
    expect(aaravSnapshot.learnerName, 'Aarav Sharma');
    expect(aaravSnapshot.grammarTopicsCompleted, 1);
    expect(aaravSnapshot.vocabularySaved, 1);
    expect(aaravSnapshot.writingCompleted, 1);
    expect(aaravSnapshot.quizzesCompleted, 1);
    expect(aaravSnapshot.overallPercent, greaterThan(0));

    // User A logs out, User B registers -> User B starts with clean 0 progress.
    await controller.signOut();
    expect(controller.decisions, isEmpty);

    now = now.add(const Duration(seconds: 5));
    await controller.registerUser(
      name: 'Priya Nair',
      email: 'priya@example.com',
      password: 'PasswordB1!',
    );
    final priyaSnapshot = controller.userProgressSnapshot;
    expect(priyaSnapshot.learnerName, 'Priya Nair');
    expect(priyaSnapshot.grammarTopicsCompleted, 0);
    expect(priyaSnapshot.vocabularySaved, 0);
    expect(priyaSnapshot.writingCompleted, 0);
    expect(priyaSnapshot.quizzesCompleted, 0);
    expect(priyaSnapshot.overallPercent, 0);

    // User B saves a communication decision; User A signs back in and sees only A's data.
    await controller.recordCommunicationDecision(
      scenario: controller.scenarios.first,
      selectedChoiceIndex: controller.scenarios.first.bestChoiceIndex,
    );
    expect(controller.userProgressSnapshot.communicationCompleted, 1);

    await controller.signOut();
    await controller.signIn(
      email: 'aarav@example.com',
      password: 'PasswordA1!',
    );
    final restoredAarav = controller.userProgressSnapshot;
    expect(restoredAarav.grammarTopicsCompleted, 1);
    expect(restoredAarav.communicationCompleted, 0);
    expect(restoredAarav.vocabularySaved, 1);
    expect(restoredAarav.writingCompleted, 1);
    expect(restoredAarav.quizzesCompleted, 1);
  });

  testWidgets('Activity screen shows signed-in user individual progress card',
      (tester) async {
    final controller = await _createInitializedController();
    await controller.registerUser(
      name: 'Aarav Sharma',
      email: 'aarav@example.com',
      password: 'PasswordA1!',
    );
    await controller.recordGrammarDecision(
      question: controller.questions.first,
      selectedOptionIndex: controller.questions.first.correctIndex,
    );

    await tester.pumpWidget(GrammoraApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Activity'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Aarav Sharma\'s Progress'), findsOneWidget);
    expect(find.text('Grammar Lessons'), findsOneWidget);
    expect(find.text('Communication Scenarios'), findsOneWidget);
    expect(find.text('Vocabulary Saved'), findsOneWidget);
    expect(find.text('Writing Prompts'), findsOneWidget);
  });

  test('GrammoraApiClient syncs auth and decisions with controller', () async {
    final recordedRequests = <String>[];
    final transport = _RecordingApiTransport((method, url, headers, body) {
      recordedRequests.add('$method $url');
      if (url.endsWith('/api/auth/register')) {
        return const ApiResponse(
          statusCode: 201,
          body: '{"token":"tok-123"}',
        );
      }
      return const ApiResponse(statusCode: 200, body: '{}');
    });

    final apiClient = GrammoraApiClient(
      baseUrl: 'http://localhost:8081',
      transport: transport,
    );
    final controller = GrammoraController(
      storage: LocalStorageService(InMemoryStorageBackend()),
      apiClient: apiClient,
    );
    await controller.initialize();

    await controller.registerUser(
      name: 'Aarav Sharma',
      email: 'aarav@example.com',
      password: 'PasswordA1!',
    );
    expect(apiClient.bearerToken, 'tok-123');

    await controller.recordGrammarDecision(
      question: controller.questions.first,
      selectedOptionIndex: controller.questions.first.correctIndex,
    );
    await controller.signOut();
    expect(apiClient.bearerToken, isNull);
    expect(
      recordedRequests,
      containsAll([
        'POST http://localhost:8081/api/auth/register',
        'POST http://localhost:8081/api/decisions',
        'POST http://localhost:8081/api/auth/logout',
      ]),
    );
  });
}

class _RecordingApiTransport implements ApiTransport {
  _RecordingApiTransport(this._handler);

  final ApiResponse Function(
    String method,
    String url,
    Map<String, String> headers,
    String? body,
  ) _handler;

  @override
  Future<ApiResponse> send({
    required String method,
    required String url,
    required Map<String, String> headers,
    String? body,
  }) async {
    return _handler(method, url, headers, body);
  }
}

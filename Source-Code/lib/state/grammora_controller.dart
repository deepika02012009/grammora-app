import 'package:flutter/material.dart';

import '../data/communication_scenarios.dart';
import '../data/grammar_curriculum.dart';
import '../models/communication_models.dart';
import '../models/grammar_models.dart';
import '../models/learning_record.dart';
import '../services/local_storage_service.dart';

/// Central offline-first state controller for Grammora.
class GrammoraController extends ChangeNotifier {
  GrammoraController({
    required LocalStorageService storage,
    DateTime Function()? clock,
  })  : _storage = storage,
        _clock = clock ?? DateTime.now;

  final LocalStorageService _storage;
  final DateTime Function() _clock;

  bool _initialized = false;
  int _selectedTabIndex = 0;
  int _quickQuestionIndex = 0;
  int? _quickSelectedOptionIndex;
  bool _quickChallengeSaved = false;

  AppPreferences _preferences = const AppPreferences();
  List<LearningDecision> _decisions = [];

  bool get isInitialized => _initialized;
  int get selectedTabIndex => _selectedTabIndex;
  ThemeMode get themeMode => _preferences.themeMode;
  int get dailyGoal => _preferences.dailyGoal;

  List<GrammarTopic> get topics => GrammarCurriculum.topics;
  List<GrammarQuestion> get questions => GrammarCurriculum.questions;
  List<CommunicationScenario> get scenarios => CommunicationScenarios.scenarios;
  List<LearningDecision> get decisions => List.unmodifiable(_decisions);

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
    final Map<String, double> result = {};
    for (final topic in topics) {
      final matching =
          _decisions.where((d) => d.topicTitle == topic.title).toList();
      if (matching.isEmpty) {
        result[topic.category] = 0.0;
      } else {
        final correct = matching.where((d) => d.isCorrect).length;
        result[topic.category] = (correct / matching.length).clamp(0.15, 1.0);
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

  Future<void> initialize() async {
    _preferences = await _storage.loadPreferences();
    _decisions = await _storage.loadDecisions();
    _initialized = true;
    notifyListeners();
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
    await _storage.savePreferences(_preferences);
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
    await _storage.saveDecisions(_decisions);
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
    await _storage.saveDecisions(_decisions);
    return decision;
  }

  Future<void> toggleBookmark(String decisionId) async {
    _decisions = _decisions.map((item) {
      if (item.id != decisionId) return item;
      return item.copyWith(bookmarked: !item.bookmarked);
    }).toList();
    notifyListeners();
    await _storage.saveDecisions(_decisions);
  }
}

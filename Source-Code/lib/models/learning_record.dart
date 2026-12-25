import 'package:flutter/material.dart';

/// Identifies whether a logged decision came from grammar, communication, vocabulary, or writing.
enum DecisionItemType {
  grammar('Grammar'),
  communication('Communication'),
  vocabulary('Vocabulary'),
  writing('Writing');

  const DecisionItemType(this.label);
  final String label;
}

/// A persistent record of a user's language choice, rationale, and optional note.
class LearningDecision {
  const LearningDecision({
    required this.id,
    required this.itemId,
    required this.itemType,
    required this.topicTitle,
    required this.promptSummary,
    required this.selectedChoice,
    required this.correctChoice,
    required this.isCorrect,
    required this.explanation,
    required this.timestampIso,
    this.userNote = '',
    this.bookmarked = false,
  });

  final String id;
  final String itemId;
  final DecisionItemType itemType;
  final String topicTitle;
  final String promptSummary;
  final String selectedChoice;
  final String correctChoice;
  final bool isCorrect;
  final String explanation;
  final String timestampIso;
  final String userNote;
  final bool bookmarked;

  LearningDecision copyWith({
    String? userNote,
    bool? bookmarked,
  }) {
    return LearningDecision(
      id: id,
      itemId: itemId,
      itemType: itemType,
      topicTitle: topicTitle,
      promptSummary: promptSummary,
      selectedChoice: selectedChoice,
      correctChoice: correctChoice,
      isCorrect: isCorrect,
      explanation: explanation,
      timestampIso: timestampIso,
      userNote: userNote ?? this.userNote,
      bookmarked: bookmarked ?? this.bookmarked,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'itemId': itemId,
        'itemType': itemType.name,
        'topicTitle': topicTitle,
        'promptSummary': promptSummary,
        'selectedChoice': selectedChoice,
        'correctChoice': correctChoice,
        'isCorrect': isCorrect,
        'explanation': explanation,
        'timestampIso': timestampIso,
        'userNote': userNote,
        'bookmarked': bookmarked,
      };

  factory LearningDecision.fromJson(Map<String, dynamic> json) {
    return LearningDecision(
      id: json['id'] as String,
      itemId: json['itemId'] as String,
      itemType: DecisionItemType.values.firstWhere(
        (value) => value.name == json['itemType'],
        orElse: () => DecisionItemType.grammar,
      ),
      topicTitle: json['topicTitle'] as String,
      promptSummary: json['promptSummary'] as String,
      selectedChoice: json['selectedChoice'] as String,
      correctChoice: json['correctChoice'] as String,
      isCorrect: json['isCorrect'] as bool,
      explanation: json['explanation'] as String,
      timestampIso: json['timestampIso'] as String,
      userNote: (json['userNote'] as String?) ?? '',
      bookmarked: (json['bookmarked'] as bool?) ?? false,
    );
  }
}

/// Completed multiple-choice grammar quiz attempt stored offline.
class QuizResult {
  const QuizResult({
    required this.id,
    required this.quizTitle,
    required this.correctCount,
    required this.totalCount,
    required this.durationSeconds,
    required this.timed,
    required this.timestampIso,
  });

  final String id;
  final String quizTitle;
  final int correctCount;
  final int totalCount;
  final int durationSeconds;
  final bool timed;
  final String timestampIso;

  int get accuracyPercent =>
      totalCount == 0 ? 0 : ((correctCount / totalCount) * 100).round();

  Map<String, dynamic> toJson() => {
        'id': id,
        'quizTitle': quizTitle,
        'correctCount': correctCount,
        'totalCount': totalCount,
        'durationSeconds': durationSeconds,
        'timed': timed,
        'timestampIso': timestampIso,
      };

  factory QuizResult.fromJson(Map<String, dynamic> json) {
    return QuizResult(
      id: json['id'] as String,
      quizTitle: json['quizTitle'] as String,
      correctCount: json['correctCount'] as int,
      totalCount: json['totalCount'] as int,
      durationSeconds: (json['durationSeconds'] as int?) ?? 0,
      timed: (json['timed'] as bool?) ?? false,
      timestampIso: json['timestampIso'] as String,
    );
  }
}

/// Tracks the learner's progress on today's 5-question daily grammar challenge.
class DailyChallengeProgress {
  const DailyChallengeProgress({
    required this.dateKey,
    this.completedQuestionIds = const [],
    this.correctCount = 0,
  });

  final String dateKey;
  final List<String> completedQuestionIds;
  final int correctCount;

  Map<String, dynamic> toJson() => {
        'dateKey': dateKey,
        'completedQuestionIds': completedQuestionIds,
        'correctCount': correctCount,
      };

  factory DailyChallengeProgress.fromJson(Map<String, dynamic> json) {
    final ids = (json['completedQuestionIds'] as List<dynamic>? ?? const [])
        .map((e) => e.toString())
        .toList();
    return DailyChallengeProgress(
      dateKey: json['dateKey'] as String,
      completedQuestionIds: ids,
      correctCount: (json['correctCount'] as int?) ?? 0,
    );
  }
}

/// User preferences persisted locally across sessions.
class AppPreferences {
  const AppPreferences({
    this.themeMode = ThemeMode.light,
    this.dailyGoal = 5,
  });

  final ThemeMode themeMode;
  final int dailyGoal;

  AppPreferences copyWith({
    ThemeMode? themeMode,
    int? dailyGoal,
  }) {
    return AppPreferences(
      themeMode: themeMode ?? this.themeMode,
      dailyGoal: dailyGoal ?? this.dailyGoal,
    );
  }
}

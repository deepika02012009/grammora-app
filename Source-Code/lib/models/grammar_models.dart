/// Difficulty tier for grammar topics and lessons.
enum GrammarLevel {
  beginner('Beginner'),
  intermediate('Intermediate'),
  advanced('Advanced');

  const GrammarLevel(this.label);
  final String label;
}

/// A concise grammar rule with plain-English explanation, examples, and tip.
class GrammarRule {
  const GrammarRule({
    required this.heading,
    required this.explanation,
    required this.correctExample,
    required this.incorrectExample,
    this.quickTip = '',
  });

  final String heading;
  final String explanation;
  final String correctExample;
  final String incorrectExample;
  final String quickTip;
}

/// A structured grammar topic in the offline curriculum.
class GrammarTopic {
  const GrammarTopic({
    required this.id,
    required this.title,
    required this.category,
    required this.level,
    required this.summary,
    required this.estimatedMinutes,
    required this.rules,
  });

  final String id;
  final String title;
  final String category;
  final GrammarLevel level;
  final String summary;
  final int estimatedMinutes;
  final List<GrammarRule> rules;
}

/// An informed-selection grammar question with rationale, hint, and trap notes.
class GrammarQuestion {
  const GrammarQuestion({
    required this.id,
    required this.topicId,
    required this.topicTitle,
    required this.prompt,
    required this.sentenceWithBlank,
    required this.options,
    required this.correctIndex,
    required this.ruleExplanation,
    required this.commonTrap,
    this.hint = '',
  });

  final String id;
  final String topicId;
  final String topicTitle;
  final String prompt;
  final String sentenceWithBlank;
  final List<String> options;
  final int correctIndex;
  final String ruleExplanation;
  final String commonTrap;
  final String hint;

  String get correctChoice => options[correctIndex];
}

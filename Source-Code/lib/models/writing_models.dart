/// An interactive word-ordering puzzle for English sentence formation.
class SentenceBuilderPrompt {
  const SentenceBuilderPrompt({
    required this.id,
    required this.title,
    required this.grammarFocus,
    required this.instruction,
    required this.scrambledTokens,
    required this.expectedSentence,
    required this.hint,
    required this.explanation,
  });

  final String id;
  final String title;
  final String grammarFocus;
  final String instruction;
  final List<String> scrambledTokens;
  final String expectedSentence;
  final String hint;
  final String explanation;
}

/// A guided English writing activity with starter template, checklist, and sample.
class WritingActivityPrompt {
  const WritingActivityPrompt({
    required this.id,
    required this.title,
    required this.contextTag,
    required this.prompt,
    required this.checklist,
    required this.starterTemplate,
    required this.sampleResponse,
    required this.focusTip,
  });

  final String id;
  final String title;
  final String contextTag;
  final String prompt;
  final List<String> checklist;
  final String starterTemplate;
  final String sampleResponse;
  final String focusTip;
}

/// A learner's saved writing submission stored locally on-device.
class WritingEntry {
  const WritingEntry({
    required this.id,
    required this.promptId,
    required this.title,
    required this.responseText,
    required this.wordCount,
    required this.timestampIso,
  });

  final String id;
  final String promptId;
  final String title;
  final String responseText;
  final int wordCount;
  final String timestampIso;

  Map<String, dynamic> toJson() => {
        'id': id,
        'promptId': promptId,
        'title': title,
        'responseText': responseText,
        'wordCount': wordCount,
        'timestampIso': timestampIso,
      };

  factory WritingEntry.fromJson(Map<String, dynamic> json) {
    return WritingEntry(
      id: json['id'] as String,
      promptId: json['promptId'] as String,
      title: json['title'] as String,
      responseText: json['responseText'] as String,
      wordCount: (json['wordCount'] as int?) ?? 0,
      timestampIso: json['timestampIso'] as String,
    );
  }
}

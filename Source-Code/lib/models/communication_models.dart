/// A reusable English communication phrase pattern with usage guidance.
class CommunicationTip {
  const CommunicationTip({
    required this.phrasePattern,
    required this.whenToUse,
    required this.exampleLine,
  });

  final String phrasePattern;
  final String whenToUse;
  final String exampleLine;
}

/// One possible response inside a communication scenario.
class DialogueChoice {
  const DialogueChoice({
    required this.text,
    required this.registerLabel,
    required this.feedback,
    required this.whyItWorks,
  });

  final String text;
  final String registerLabel;
  final String feedback;
  final String whyItWorks;
}

/// A real-world English communication lesson focused on tone, phrases, and clarity.
class CommunicationScenario {
  const CommunicationScenario({
    required this.id,
    required this.title,
    required this.context,
    required this.registerTag,
    required this.situation,
    required this.speakerPrompt,
    required this.choices,
    required this.bestChoiceIndex,
    this.partnerLine = '',
    this.keyPhrases = const [],
    this.estimatedMinutes = 4,
  });

  final String id;
  final String title;
  final String context;
  final String registerTag;
  final String situation;
  final String speakerPrompt;
  final List<DialogueChoice> choices;
  final int bestChoiceIndex;
  final String partnerLine;
  final List<CommunicationTip> keyPhrases;
  final int estimatedMinutes;

  DialogueChoice get bestChoice => choices[bestChoiceIndex];
}

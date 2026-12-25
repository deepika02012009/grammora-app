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

/// A real-world English communication scenario focused on tone and clarity.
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
  });

  final String id;
  final String title;
  final String context;
  final String registerTag;
  final String situation;
  final String speakerPrompt;
  final List<DialogueChoice> choices;
  final int bestChoiceIndex;

  DialogueChoice get bestChoice => choices[bestChoiceIndex];
}

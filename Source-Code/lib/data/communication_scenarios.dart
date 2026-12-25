import '../models/communication_models.dart';

/// Offline bundled real-world communication and register scenarios.
class CommunicationScenarios {
  CommunicationScenarios._();

  static const List<CommunicationScenario> scenarios = [
    CommunicationScenario(
      id: 'comm-deadline-extension',
      title: 'Requesting a Timeline Adjustment',
      context: 'Workplace Email',
      registerTag: 'Polite & Proactive',
      situation:
          'You need 24 extra hours to verify report numbers before sending them to your manager.',
      speakerPrompt: 'Which message keeps trust high and states a clear plan?',
      bestChoiceIndex: 1,
      choices: [
        DialogueChoice(
          text: 'I cannot finish it today. I will send it tomorrow.',
          registerLabel: 'Too Blunt',
          feedback: 'Clear, but sounds abrupt without context or a specific time.',
          whyItWorks: 'Adding a brief reason and exact time improves confidence.',
        ),
        DialogueChoice(
          text:
              'I am double-checking the final figures so everything is accurate. Could I send this by 10 AM tomorrow?',
          registerLabel: 'Balanced & Professional',
          feedback:
              'Strong choice: explains the quality focus and proposes a concrete deadline.',
          whyItWorks:
              'Pairs accountability with a courteous modal question ("Could I...").',
        ),
        DialogueChoice(
          text: 'Sorry sorry, super busy right now, maybe tomorrow?',
          registerLabel: 'Overly Casual',
          feedback: 'Too informal and uncertain for a manager update.',
          whyItWorks: 'Avoid vague qualifiers like "maybe" in status updates.',
        ),
      ],
    ),
    CommunicationScenario(
      id: 'comm-clarify-meeting',
      title: 'Asking Someone to Repeat Politely',
      context: 'Live Conversation',
      registerTag: 'Courteous & Clear',
      situation:
          'During a call, a colleague speaks quickly and you miss a key requirement.',
      speakerPrompt: 'How do you ask for clarification smoothly?',
      bestChoiceIndex: 0,
      choices: [
        DialogueChoice(
          text:
              'Just to make sure I captured that right, could you repeat the second requirement?',
          registerLabel: 'Collaborative',
          feedback:
              'Excellent: frames the question around accuracy and keeps the conversation warm.',
          whyItWorks:
              'Uses "Just to make sure..." to signal engagement rather than confusion.',
        ),
        DialogueChoice(
          text: 'What? You spoke too fast.',
          registerLabel: 'Confrontational',
          feedback: 'Puts the listener on the defensive.',
          whyItWorks: 'Focus on confirming understanding instead of blaming speed.',
        ),
        DialogueChoice(
          text: 'Repeat again please.',
          registerLabel: 'Redundant & Abrupt',
          feedback: '"Repeat again" is repetitive and sounds like a command.',
          whyItWorks: '"Repeat" already means "say again"; soften with "could you".',
        ),
      ],
    ),
    CommunicationScenario(
      id: 'comm-disagree-respectfully',
      title: 'Sharing a Different Viewpoint',
      context: 'Team Discussion',
      registerTag: 'Constructive',
      situation:
          'A teammate suggests skipping user testing to launch two days earlier.',
      speakerPrompt: 'Which response expresses concern respectfully?',
      bestChoiceIndex: 2,
      choices: [
        DialogueChoice(
          text: 'That is a terrible idea and will break everything.',
          registerLabel: 'Harsh',
          feedback: 'Dismisses the teammate directly and shuts down dialogue.',
          whyItWorks: 'Critique risks objectively rather than labeling the idea.',
        ),
        DialogueChoice(
          text: 'Whatever you say is fine with me.',
          registerLabel: 'Passive',
          feedback: 'Avoids conflict, but hides a real project risk.',
          whyItWorks: 'Good communicators voice important trade-offs clearly.',
        ),
        DialogueChoice(
          text:
              'I see the benefit of launching early, though skipping testing could create support issues. Could we run a quick 2-hour check first?',
          registerLabel: 'Constructive & Solution-Focused',
          feedback:
              'Ideal: acknowledges the goal, names the risk, and offers a practical compromise.',
          whyItWorks:
              'Acknowledge + concern ("though...") + actionable next step works across teams.',
        ),
      ],
    ),
  ];
}

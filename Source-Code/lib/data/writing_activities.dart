import '../models/writing_models.dart';

/// Offline sentence formation puzzles and guided English writing prompts.
class WritingActivities {
  WritingActivities._();

  static const List<SentenceBuilderPrompt> sentenceBuilders = [
    SentenceBuilderPrompt(
      id: 'sb-polite-request',
      title: 'Polite Request Word Order',
      grammarFocus: 'Modals & Gerunds',
      instruction: 'Tap the words in order to form a polite workplace request.',
      scrambledTokens: ['mind', 'you', 'the', 'Would', 'reviewing', 'draft?'],
      expectedSentence: 'Would you mind reviewing the draft?',
      hint: 'Start with "Would you mind...", followed by an -ing verb.',
      explanation:
          '"Would you mind" always takes a gerund (-ing verb) without "to".',
    ),
    SentenceBuilderPrompt(
      id: 'sb-look-forward',
      title: 'Email Closing Precision',
      grammarFocus: 'Prepositional "To"',
      instruction: 'Arrange the tokens into a natural email closing line.',
      scrambledTokens: ['to', 'forward', 'meeting', 'I', 'look', 'tomorrow.', 'you'],
      expectedSentence: 'I look forward to meeting you tomorrow.',
      hint: 'Begin with subject + verb ("I look forward to...").',
      explanation:
          '"To" is a preposition in "look forward to", so it takes "meeting".',
    ),
    SentenceBuilderPrompt(
      id: 'sb-first-conditional',
      title: 'Future Plan (If-Clause)',
      grammarFocus: 'First Conditional',
      instruction: 'Build a clear conditional sentence for a future plan.',
      scrambledTokens: ['will', 'she', 'If', 'early,', 'we', 'calls', 'start.'],
      expectedSentence: 'If she calls early, we will start.',
      hint: 'Put the "If she..." condition first without "will" in that half.',
      explanation:
          'First Conditional uses Present Simple after "if" and "will" in the result clause.',
    ),
    SentenceBuilderPrompt(
      id: 'sb-present-perfect',
      title: 'Ongoing Progress Update',
      grammarFocus: 'Present Perfect',
      instruction: 'Form a clear progress sentence connected to this week.',
      scrambledTokens: ['three', 'has', 'She', 'completed', 'this', 'lessons', 'week.'],
      expectedSentence: 'She has completed three lessons this week.',
      hint: 'Follow "She has..." with the past participle.',
      explanation:
          '"This week" is an open time window, so Present Perfect ("has completed") fits.',
    ),
    SentenceBuilderPrompt(
      id: 'sb-subject-verb',
      title: 'Agreement with "Everyone"',
      grammarFocus: 'Subject-Verb Agreement',
      instruction: 'Order the words into an accurate singular-verb sentence.',
      scrambledTokens: ['a', 'has', 'in', 'Everyone', 'team', 'our', 'voice.'],
      expectedSentence: 'Everyone in our team has a voice.',
      hint: 'Start with "Everyone in our team..." and pick the singular verb.',
      explanation:
          '"Everyone" is grammatically singular, so it pairs with "has".',
    ),
    SentenceBuilderPrompt(
      id: 'sb-active-voice',
      title: 'Clear Active Voice',
      grammarFocus: 'Active Style',
      instruction: 'Build a crisp active-voice sentence naming the doer first.',
      scrambledTokens: ['before', 'the', 'Maya', 'notes', 'shared', 'noon.'],
      expectedSentence: 'Maya shared the notes before noon.',
      hint: 'Start directly with the person taking action ("Maya").',
      explanation:
          'Active voice puts the doer first for clear, direct communication.',
    ),
  ];

  static const List<WritingActivityPrompt> writingPrompts = [
    WritingActivityPrompt(
      id: 'write-followup-email',
      title: 'Polite Follow-Up Email',
      contextTag: 'Workplace Email',
      prompt:
          'Write a 2–3 sentence email following up on a report you sent earlier this week.',
      checklist: [
        'Use a warm greeting (e.g., "Hi")',
        'Mention what you are following up on',
        'Ask politely with "Could you..." or "please"',
      ],
      starterTemplate:
          'Hi [Name], I wanted to gently follow up on the report I sent on Monday. Could you confirm if the numbers look good so we can finalize the deck?',
      sampleResponse:
          'Hi Priya, I wanted to gently follow up on the Q3 summary I sent on Monday. Whenever you have a moment, could you confirm whether the figures look accurate so we can share them tomorrow?',
      focusTip: 'Keep the request specific and easy to answer in one line.',
    ),
    WritingActivityPrompt(
      id: 'write-daily-standup',
      title: 'Clear Daily Update',
      contextTag: 'Team Stand-Up',
      prompt:
          'Write a short update covering what you finished yesterday and what you will work on today.',
      checklist: [
        'Use Past Simple for yesterday\'s finished work',
        'State today\'s main focus clearly',
        'Keep sentences active and concise',
      ],
      starterTemplate:
          'Yesterday I completed [task]. Today I am focusing on [next step], and I will share an update by [time].',
      sampleResponse:
          'Yesterday I reviewed the client onboarding slides and fixed two typos. Today I am preparing the Q&A notes, and I will share the updated file before 4 PM.',
      focusTip: 'Pair Past Simple ("reviewed") with a clear future plan ("will share").',
    ),
    WritingActivityPrompt(
      id: 'write-feedback-note',
      title: 'Constructive Peer Feedback',
      contextTag: 'Peer Review',
      prompt:
          'Write a supportive 2–3 sentence note praising one strength and suggesting one improvement.',
      checklist: [
        'Highlight one specific strength',
        'Offer one constructive suggestion',
        'Keep tone encouraging and respectful',
      ],
      starterTemplate:
          'Your [strength] really worked well! One small tweak that could make it even clearer is [suggestion].',
      sampleResponse:
          'Your opening example made the grammar rule easy to understand right away! One small tweak that could make the summary even stronger is shortening the last bullet into a single active sentence.',
      focusTip: 'Specific praise + one practical suggestion builds trust.',
    ),
    WritingActivityPrompt(
      id: 'write-meeting-request',
      title: 'Scheduling a Quick Call',
      contextTag: 'Calendar & Scheduling',
      prompt:
          'Write a short message proposing a 15-minute call and offering two clear time options.',
      checklist: [
        'State the purpose of the call',
        'Use "at" for time and "on" for day',
        'End with a polite question',
      ],
      starterTemplate:
          'Hi [Name], could we hop on a 15-minute call to align on [topic]? Would [day] at [time] work for you?',
      sampleResponse:
          'Hi Arjun, could we have a quick 15-minute call to align on next week\'s workshop agenda? Would you be free at 11 AM on Thursday or Friday?',
      focusTip: 'Use "at" before clock times and "on" before days of the week.',
    ),
    WritingActivityPrompt(
      id: 'write-self-intro',
      title: 'Confident Short Bio',
      contextTag: 'Networking & Interviews',
      prompt:
          'Write a 2–3 sentence introduction describing your role, key strength, and current learning goal.',
      checklist: [
        'Use Simple Present for your current focus',
        'Include one concrete strength or interest',
        'Use parallel verb forms if listing skills',
      ],
      starterTemplate:
          'I am a [role] focused on [area]. I enjoy [skill 1] and [skill 2], and right now I am strengthening my [goal].',
      sampleResponse:
          'I am a product coordinator focused on clear customer communication. I enjoy organizing workflows, writing concise guides, and helping teammates collaborate smoothly.',
      focusTip: 'Check lists so every verb stays in the same form (-ing or base).',
    ),
  ];
}

import '../models/grammar_models.dart';

/// Offline bundled English grammar topics and informed-selection questions.
class GrammarCurriculum {
  GrammarCurriculum._();

  static const List<GrammarTopic> topics = [
    GrammarTopic(
      id: 'tenses-perfect',
      title: 'Present Perfect vs. Past Simple',
      category: 'Verb Tenses',
      level: GrammarLevel.intermediate,
      summary:
          'Choose accurately between finished past events and past actions connected to now.',
      estimatedMinutes: 6,
      rules: [
        GrammarRule(
          heading: 'Finished time markers require Past Simple',
          explanation:
              'Use Past Simple when the sentence names a completed time such as yesterday, last week, or in 2022.',
          correctExample: 'We launched the updated portal last Tuesday.',
          incorrectExample: 'We have launched the updated portal last Tuesday.',
        ),
        GrammarRule(
          heading: 'Ongoing relevance uses Present Perfect',
          explanation:
              'Use Present Perfect when the result matters right now or the time window is still open.',
          correctExample: 'She has submitted three drafts this week.',
          incorrectExample: 'She submitted three drafts since Monday.',
        ),
      ],
    ),
    GrammarTopic(
      id: 'prepositions-precision',
      title: 'Prepositions in Context',
      category: 'Prepositions',
      level: GrammarLevel.beginner,
      summary:
          'Master natural collocations like look forward to, depend on, and arrive at/in.',
      estimatedMinutes: 5,
      rules: [
        GrammarRule(
          heading: 'Gerunds after prepositional "to"',
          explanation:
              'In phrases like "look forward to" or "be committed to", "to" is a preposition, so follow it with a noun or -ing verb.',
          correctExample: 'I look forward to meeting your team tomorrow.',
          incorrectExample: 'I look forward to meet your team tomorrow.',
        ),
      ],
    ),
    GrammarTopic(
      id: 'articles-specificity',
      title: 'Articles & Determiners',
      category: 'Articles',
      level: GrammarLevel.beginner,
      summary:
          'Decide between a, an, the, and zero article with clarity and confidence.',
      estimatedMinutes: 5,
      rules: [
        GrammarRule(
          heading: 'Sound governs a vs. an',
          explanation:
              'Choose "a" or "an" by the opening sound of the next word, not its spelling.',
          correctExample: 'It took an hour to prepare a concise summary.',
          incorrectExample: 'It took a hour to prepare an concise summary.',
        ),
      ],
    ),
    GrammarTopic(
      id: 'modals-tone',
      title: 'Modals & Polite Requests',
      category: 'Clauses & Modals',
      level: GrammarLevel.intermediate,
      summary:
          'Soften requests and express probability naturally in workplace communication.',
      estimatedMinutes: 7,
      rules: [
        GrammarRule(
          heading: 'Could & Would for diplomatic requests',
          explanation:
              'Use "Could you..." or "Would you mind + -ing..." to sound collaborative rather than abrupt.',
          correctExample: 'Would you mind sharing the final figures by noon?',
          incorrectExample: 'Would you mind to share the final figures by noon?',
        ),
      ],
    ),
  ];

  static const List<GrammarQuestion> questions = [
    GrammarQuestion(
      id: 'q-look-forward',
      topicId: 'prepositions-precision',
      topicTitle: 'Prepositions in Context',
      prompt: 'Select the natural, grammatically accurate closing line:',
      sentenceWithBlank: 'I look forward to ____ with you next Monday.',
      options: [
        'meet',
        'meeting',
        'met',
      ],
      correctIndex: 1,
      ruleExplanation:
          'Here, "to" is a preposition rather than an infinitive marker, so it must be followed by a gerund ("meeting") or noun.',
      commonTrap:
          'Learners often use "meet" because "to + base verb" feels familiar after verbs like "want to".',
    ),
    GrammarQuestion(
      id: 'q-past-marker',
      topicId: 'tenses-perfect',
      topicTitle: 'Present Perfect vs. Past Simple',
      prompt: 'Choose the verb form that fits the time marker:',
      sentenceWithBlank: 'Our team ____ the client proposal yesterday afternoon.',
      options: [
        'has finalized',
        'finalized',
        'have finalized',
      ],
      correctIndex: 1,
      ruleExplanation:
          '"Yesterday afternoon" marks a finished time period, so Past Simple ("finalized") is required.',
      commonTrap:
          'Present Perfect ("has finalized") cannot be paired with a specific finished past time.',
    ),
    GrammarQuestion(
      id: 'q-article-sound',
      topicId: 'articles-specificity',
      topicTitle: 'Articles & Determiners',
      prompt: 'Pick the accurate article before a silent-h noun:',
      sentenceWithBlank: 'Please give me ____ honest assessment of the draft.',
      options: [
        'a',
        'an',
        'the',
      ],
      correctIndex: 1,
      ruleExplanation:
          'Because "honest" begins with a vowel sound (/ɒ/), it takes "an" rather than "a".',
      commonTrap:
          'Choosing "a" just because the word starts with the consonant letter "h".',
    ),
    GrammarQuestion(
      id: 'q-polite-mind',
      topicId: 'modals-tone',
      topicTitle: 'Modals & Polite Requests',
      prompt: 'Complete the polite workplace request:',
      sentenceWithBlank: 'Would you mind ____ the slides before our call?',
      options: [
        'reviewing',
        'to review',
        'review',
      ],
      correctIndex: 0,
      ruleExplanation:
          'The expression "Would you mind..." always takes a gerund (-ing verb) when asking someone to do something.',
      commonTrap:
          'Using an infinitive ("to review") instead of the -ing form after "mind".',
    ),
  ];
}

import '../models/grammar_models.dart';

/// Offline bundled English grammar topics with simple explanations and examples.
class GrammarCurriculum {
  GrammarCurriculum._();

  static const List<GrammarTopic> topics = [
    GrammarTopic(
      id: 'subject-verb-agreement',
      title: 'Subject-Verb Agreement',
      category: 'Sentence Basics',
      level: GrammarLevel.beginner,
      summary:
          'Match singular and plural subjects with the right verb form effortlessly.',
      estimatedMinutes: 5,
      rules: [
        GrammarRule(
          heading: 'One subject takes a singular verb',
          explanation:
              'When the main subject is one person or thing, add -s or -es to present-tense verbs (he, she, it, the report).',
          correctExample: 'The weekly report arrives every Monday morning.',
          incorrectExample: 'The weekly report arrive every Monday morning.',
          quickTip: 'Ignore extra words between the subject and verb, like "of the sales team".',
        ),
        GrammarRule(
          heading: 'Words like "everyone" and "each" are singular',
          explanation:
              'Even though "everyone", "everybody", and "each" feel plural in meaning, they always take a singular verb.',
          correctExample: 'Everyone in our office has a personal mentor.',
          incorrectExample: 'Everyone in our office have a personal mentor.',
          quickTip: 'Think of "every-ONE" and "each one" as one single unit.',
        ),
      ],
    ),
    GrammarTopic(
      id: 'articles-specificity',
      title: 'Articles: A, An, and The',
      category: 'Articles',
      level: GrammarLevel.beginner,
      summary:
          'Decide between a, an, the, and no article with simple sound and context rules.',
      estimatedMinutes: 5,
      rules: [
        GrammarRule(
          heading: 'Listen to the opening sound for "a" vs. "an"',
          explanation:
              'Use "an" before a vowel sound (a, e, i, o, u) and "a" before a consonant sound—even when the spelling tricks you.',
          correctExample: 'It took an hour to prepare a university guide.',
          incorrectExample: 'It took a hour to prepare an university guide.',
          quickTip: '"Hour" starts with an "ow" sound (an hour); "university" starts with a "y" sound (a university).',
        ),
        GrammarRule(
          heading: 'Use "the" for something specific or already known',
          explanation:
              'Use "a/an" when mentioning something for the first time, and "the" when both speaker and listener know which one.',
          correctExample: 'I sent an email earlier. Did you read the email?',
          incorrectExample: 'I sent the email earlier when introducing a brand-new topic.',
          quickTip: '"A" = any one; "The" = that exact one.',
        ),
      ],
    ),
    GrammarTopic(
      id: 'prepositions-precision',
      title: 'Prepositions: In, On, At & "To"',
      category: 'Prepositions',
      level: GrammarLevel.beginner,
      summary:
          'Use natural prepositions for time, places, and everyday verb phrases.',
      estimatedMinutes: 6,
      rules: [
        GrammarRule(
          heading: 'In (big), On (medium), At (exact)',
          explanation:
              'Use "in" for months, years, and cities; "on" for days and dates; and "at" for exact clock times and specific spots.',
          correctExample: 'Our workshop starts at 9:30 AM on Friday in Pune.',
          incorrectExample: 'Our workshop starts in 9:30 AM at Friday on Pune.',
          quickTip: 'Imagine a pyramid: IN (wide month/city) → ON (day/street) → AT (exact minute/door).',
        ),
        GrammarRule(
          heading: 'Use -ing after "look forward to"',
          explanation:
              'In phrases like "look forward to" or "be used to", "to" is a preposition, so follow it with a noun or an -ing verb.',
          correctExample: 'I look forward to meeting your team tomorrow.',
          incorrectExample: 'I look forward to meet your team tomorrow.',
          quickTip: 'Test it with a noun: "I look forward to the call" works, so "meeting" works too.',
        ),
      ],
    ),
    GrammarTopic(
      id: 'countable-uncountable',
      title: 'Countable vs. Uncountable Nouns',
      category: 'Nouns & Quantifiers',
      level: GrammarLevel.beginner,
      summary:
          'Avoid common plural mistakes with words like advice, information, and feedback.',
      estimatedMinutes: 4,
      rules: [
        GrammarRule(
          heading: 'No "-s" on uncountable nouns',
          explanation:
              'Words such as "information", "advice", "feedback", "luggage", and "equipment" represent a whole idea and stay singular.',
          correctExample: 'Thank you for the helpful advice and feedback.',
          incorrectExample: 'Thank you for the helpful advices and feedbacks.',
          quickTip: 'Say "a piece of advice" or "some feedback" instead of adding -s.',
        ),
        GrammarRule(
          heading: 'Many/Few vs. Much/Little',
          explanation:
              'Use "many" and "few" for things you can count (emails, books), and "much" and "little" for uncountable nouns (time, water).',
          correctExample: 'We have many ideas, but very little time left.',
          incorrectExample: 'We have much ideas, but very few time left.',
          quickTip: 'If you can put a number in front ("3 emails"), use "many" or "few".',
        ),
      ],
    ),
    GrammarTopic(
      id: 'tenses-perfect',
      title: 'Present Perfect vs. Past Simple',
      category: 'Verb Tenses',
      level: GrammarLevel.intermediate,
      summary:
          'Choose cleanly between finished past events and actions connected to right now.',
      estimatedMinutes: 6,
      rules: [
        GrammarRule(
          heading: 'Finished time markers need Past Simple',
          explanation:
              'When your sentence names a closed past time—like "yesterday", "last week", or "in 2022"—use the simple past verb.',
          correctExample: 'We launched the updated portal last Tuesday.',
          incorrectExample: 'We have launched the updated portal last Tuesday.',
          quickTip: 'If the time on the calendar is completely over, stick to Past Simple.',
        ),
        GrammarRule(
          heading: 'Open time or present results use Present Perfect',
          explanation:
              'Use "have/has + past participle" when the time period is still open ("this week", "since Monday") or the result affects now.',
          correctExample: 'She has submitted three drafts this week.',
          incorrectExample: 'She submitted three drafts since Monday.',
          quickTip: 'Words like "since", "for", "already", and "yet" usually pair with Present Perfect.',
        ),
      ],
    ),
    GrammarTopic(
      id: 'modals-tone',
      title: 'Modals & Polite Requests',
      category: 'Clauses & Modals',
      level: GrammarLevel.intermediate,
      summary:
          'Sound polite, clear, and confident when making requests or giving advice.',
      estimatedMinutes: 6,
      rules: [
        GrammarRule(
          heading: 'Soften requests with "Could" and "Would you mind"',
          explanation:
              'Instead of direct commands, use "Could you..." or "Would you mind + -ing..." to make workplace requests sound friendly.',
          correctExample: 'Would you mind sharing the final figures by noon?',
          incorrectExample: 'Would you mind to share the final figures by noon?',
          quickTip: 'Always use an -ing verb immediately after "Would you mind...".',
        ),
        GrammarRule(
          heading: 'Use base verbs right after modal verbs',
          explanation:
              'Modal verbs (can, could, should, must, might) are followed directly by the base verb without "to" or "-s".',
          correctExample: 'She should review the summary before sending it.',
          incorrectExample: 'She should to reviews the summary before sending it.',
          quickTip: 'Modal + base verb: "can go", "should check", "might help".',
        ),
      ],
    ),
    GrammarTopic(
      id: 'conditionals-if',
      title: 'Conditionals (If-Clauses)',
      category: 'Conditionals',
      level: GrammarLevel.intermediate,
      summary:
          'Talk clearly about real future plans and imaginary what-if situations.',
      estimatedMinutes: 7,
      rules: [
        GrammarRule(
          heading: 'Real future plans (First Conditional)',
          explanation:
              'For likely situations, use Present Simple in the "if" part and "will + verb" in the result part—do not put "will" after "if".',
          correctExample: 'If the client approves today, we will start tomorrow.',
          incorrectExample: 'If the client will approve today, we will start tomorrow.',
          quickTip: 'Keep "will" out of the "if" half of the sentence.',
        ),
        GrammarRule(
          heading: 'Imaginary situations (Second Conditional)',
          explanation:
              'For unlikely or imaginary scenarios right now, use Past Simple after "if" and "would + verb" in the main clause.',
          correctExample: 'If I had more time, I would practice speaking daily.',
          incorrectExample: 'If I have more time, I would practice speaking daily.',
          quickTip: 'Pair "Past Simple" with "would" to show you are imagining.',
        ),
      ],
    ),
    GrammarTopic(
      id: 'active-passive-parallel',
      title: 'Active Voice & Parallel Structure',
      category: 'Style & Clarity',
      level: GrammarLevel.advanced,
      summary:
          'Write crisp, balanced sentences by matching verb forms and keeping actors clear.',
      estimatedMinutes: 6,
      rules: [
        GrammarRule(
          heading: 'Prefer active voice for direct communication',
          explanation:
              'Active voice puts the doer first, making emails and updates shorter and easier to act on.',
          correctExample: 'Maya updated the schedule before the stand-up.',
          incorrectExample: 'The schedule was updated by Maya before the stand-up.',
          quickTip: 'Use passive voice only when the actor is unknown or unimportant.',
        ),
        GrammarRule(
          heading: 'Keep items in a list in the same grammar form',
          explanation:
              'Parallelism means matching nouns with nouns or -ing verbs with -ing verbs inside a list.',
          correctExample: 'Our app helps you read rules, practice choices, and track progress.',
          incorrectExample: 'Our app helps you read rules, practicing choices, and to track progress.',
          quickTip: 'Check every item after "and" so all verbs wear the same outfit.',
        ),
      ],
    ),
  ];

  static const List<GrammarQuestion> questions = [
    GrammarQuestion(
      id: 'q-subject-everyone',
      topicId: 'subject-verb-agreement',
      topicTitle: 'Subject-Verb Agreement',
      prompt: 'Choose the verb that agrees with "everyone":',
      sentenceWithBlank: 'Everyone in the workshop ____ a workbook.',
      options: [
        'have',
        'has',
        'are having',
      ],
      correctIndex: 1,
      ruleExplanation:
          '"Everyone" is a singular pronoun, so it always pairs with the singular verb "has".',
      commonTrap:
          'Thinking "everyone" means many people and picking the plural verb "have".',
    ),
    GrammarQuestion(
      id: 'q-article-sound',
      topicId: 'articles-specificity',
      topicTitle: 'Articles: A, An, and The',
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
      id: 'q-look-forward',
      topicId: 'prepositions-precision',
      topicTitle: 'Prepositions: In, On, At & "To"',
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
      id: 'q-uncountable-advice',
      topicId: 'countable-uncountable',
      topicTitle: 'Countable vs. Uncountable Nouns',
      prompt: 'Select the natural uncountable noun phrasing:',
      sentenceWithBlank: 'Our mentor shared ____ before the presentation.',
      options: [
        'many advices',
        'useful advice',
        'an advice',
      ],
      correctIndex: 1,
      ruleExplanation:
          '"Advice" is uncountable in English, so it never takes "-s" or "a/an" directly.',
      commonTrap:
          'Adding "-s" ("advices") or using "an" before uncountable nouns like advice or information.',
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
    GrammarQuestion(
      id: 'q-first-conditional',
      topicId: 'conditionals-if',
      topicTitle: 'Conditionals (If-Clauses)',
      prompt: 'Pick the correct real-future conditional verb:',
      sentenceWithBlank: 'If she ____ early, we will review the agenda together.',
      options: [
        'will arrive',
        'arrives',
        'arrived',
      ],
      correctIndex: 1,
      ruleExplanation:
          'In a real future conditional, use Present Simple ("arrives") in the "if" clause and "will" in the result clause.',
      commonTrap:
          'Putting "will" inside both clauses ("If she will arrive...").',
    ),
    GrammarQuestion(
      id: 'q-parallel-list',
      topicId: 'active-passive-parallel',
      topicTitle: 'Active Voice & Parallel Structure',
      prompt: 'Keep the sentence balanced with parallel structure:',
      sentenceWithBlank: 'Good speakers listen carefully, speak clearly, and ____ questions warmly.',
      options: [
        'answering',
        'to answer',
        'answer',
      ],
      correctIndex: 2,
      ruleExplanation:
          'Because the first two verbs are base present forms ("listen", "speak"), the third must also be "answer".',
      commonTrap:
          'Switching to "-ing" or "to + verb" on the final item of a list.',
    ),
  ];
}

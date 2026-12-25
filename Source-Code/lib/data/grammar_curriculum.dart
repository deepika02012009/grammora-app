import '../models/grammar_models.dart';

/// Offline bundled English grammar topics with simple explanations and examples.
class GrammarCurriculum {
  GrammarCurriculum._();

  static const List<GrammarTopic> topics = [
    GrammarTopic(
      id: 'nouns-essentials',
      title: 'Nouns: Types, Plurals & Possessives',
      category: 'Nouns',
      level: GrammarLevel.beginner,
      summary:
          'Name people, places, ideas, plurals, and ownership accurately in everyday writing.',
      estimatedMinutes: 5,
      rules: [
        GrammarRule(
          heading: 'Common vs. Proper Nouns',
          explanation:
              'Common nouns name general things (city, teacher), while proper nouns name specific ones and always start with a capital letter (London, Ms. Rao).',
          correctExample: 'My mentor, Priya, lives in Bengaluru.',
          incorrectExample: 'My mentor, priya, lives in bengaluru.',
          quickTip: 'Capitalize specific names of people, places, days, and months.',
        ),
        GrammarRule(
          heading: 'Apostrophes show ownership, not plurals',
          explanation:
              'Add "\'s" to a singular noun to show ownership ("the student\'s notes"), and put the apostrophe after "s" for plural owners ("the students\' lounge").',
          correctExample: 'The manager\'s feedback helped all three teams.',
          incorrectExample: 'The managers feedback helped all three team\'s.',
          quickTip: 'Never add an apostrophe just to make a regular noun plural.',
        ),
      ],
    ),
    GrammarTopic(
      id: 'pronouns-clarity',
      title: 'Pronouns: Subject, Object & Possessive',
      category: 'Pronouns',
      level: GrammarLevel.beginner,
      summary:
          'Choose the right pronoun (I vs. me, who vs. whom, its vs. it\'s) without guesswork.',
      estimatedMinutes: 5,
      rules: [
        GrammarRule(
          heading: 'Use object pronouns after prepositions',
          explanation:
              'After words like "between", "for", "with", and "to", always use object pronouns (me, him, her, us, them)—never "I" or "he".',
          correctExample: 'Let\'s keep this update between you and me.',
          incorrectExample: 'Let\'s keep this update between you and I.',
          quickTip: 'Drop the other person to test: "for me" sounds natural, "for I" does not.',
        ),
        GrammarRule(
          heading: 'Its (ownership) vs. It\'s (it is)',
          explanation:
              '"Its" shows something belongs to an object or animal, whereas "it\'s" is always short for "it is" or "it has".',
          correctExample: 'The phone lost its signal, so it\'s reconnecting now.',
          incorrectExample: 'The phone lost it\'s signal, so its reconnecting now.',
          quickTip: 'Try replacing it with "it is"—if it makes sense, use "it\'s".',
        ),
      ],
    ),
    GrammarTopic(
      id: 'verbs-foundations',
      title: 'Verbs: Action, Linking & Helping',
      category: 'Verbs',
      level: GrammarLevel.beginner,
      summary:
          'Understand main action verbs, linking verbs, and helping verbs like do, does, and did.',
      estimatedMinutes: 5,
      rules: [
        GrammarRule(
          heading: 'Use base verbs after "do", "does", and "did"',
          explanation:
              'When you ask a question or make a negative with "do/does/did", the helping verb carries the tense, so the main verb stays in base form.',
          correctExample: 'Did you send the agenda before the meeting?',
          incorrectExample: 'Did you sent the agenda before the meeting?',
          quickTip: 'Think "one past marker is enough": "Did" already shows past time.',
        ),
        GrammarRule(
          heading: 'Linking verbs describe a state, not an action',
          explanation:
              'Verbs like "be", "seem", "feel", "look", and "taste" connect the subject to a description (adjective), not an adverb.',
          correctExample: 'Your presentation looks clear and well organized.',
          incorrectExample: 'Your presentation looks clearly and well organized.',
          quickTip: 'If you can swap the verb with "is" ("looks clear" → "is clear"), it is a linking verb.',
        ),
      ],
    ),
    GrammarTopic(
      id: 'tenses-core',
      title: 'Tenses: Present, Past & Future Basics',
      category: 'Verb Tenses',
      level: GrammarLevel.beginner,
      summary:
          'Express daily habits, actions happening right now, past events, and future plans clearly.',
      estimatedMinutes: 6,
      rules: [
        GrammarRule(
          heading: 'Simple Present (habits) vs. Present Continuous (now)',
          explanation:
              'Use Simple Present for routines and facts ("I read daily"), and Present Continuous (am/is/are + -ing) for actions happening right now.',
          correctExample: 'She writes weekly reports, and right now she is editing one.',
          incorrectExample: 'She is writing weekly reports every Friday morning.',
          quickTip: 'Routine words like "always", "usually", and "every day" pair with Simple Present.',
        ),
        GrammarRule(
          heading: 'Simple Past vs. Simple Future',
          explanation:
              'Use Simple Past for completed actions ("visited yesterday"), and "will + base verb" or "going to" for future plans.',
          correctExample: 'We reviewed the slides yesterday and will present tomorrow.',
          incorrectExample: 'We review the slides yesterday and will presented tomorrow.',
          quickTip: 'Never add "-ed" or "-s" after "will"—always keep the base verb.',
        ),
      ],
    ),
    GrammarTopic(
      id: 'adjectives-descriptive',
      title: 'Adjectives: Comparisons & -ed / -ing',
      category: 'Adjectives',
      level: GrammarLevel.beginner,
      summary:
          'Describe people, ideas, and comparisons naturally without double comparatives.',
      estimatedMinutes: 5,
      rules: [
        GrammarRule(
          heading: 'Use -er or "more", never both together',
          explanation:
              'Short one-syllable adjectives take "-er" ("faster"), while longer adjectives take "more" ("more helpful"). Never combine both.',
          correctExample: 'This checklist is clearer and more practical than the old one.',
          incorrectExample: 'This checklist is more clearer than the old one.',
          quickTip: 'One comparison marker per adjective: either "-er" OR "more".',
        ),
        GrammarRule(
          heading: 'Adjectives ending in "-ed" vs. "-ing"',
          explanation:
              '"-ed" adjectives describe how a person feels ("interested", "excited"), while "-ing" adjectives describe what causes the feeling ("interesting", "exciting").',
          correctExample: 'The workshop was engaging, so the learners felt motivated.',
          incorrectExample: 'The workshop was engaged, so the learners felt motivating.',
          quickTip: '"-ed" = experienced by a person; "-ing" = inspiring the feeling.',
        ),
      ],
    ),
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
      category: 'Nouns',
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
      id: 'q-nouns-possessive',
      topicId: 'nouns-essentials',
      topicTitle: 'Nouns: Types, Plurals & Possessives',
      prompt: 'Choose the accurate possessive noun:',
      sentenceWithBlank: 'We reviewed the ____ notes before the presentation.',
      options: [
        'speakers notes',
        'speaker\'s',
        'speaker\'s\'',
        'speakers\'s',
      ],
      correctIndex: 1,
      ruleExplanation:
          'Use an apostrophe + s ("speaker\'s") to show that the notes belong to one speaker.',
      commonTrap:
          'Leaving out the apostrophe or adding extra plural punctuation.',
      hint: 'One speaker owns the notes, so use singular possessive (\'s).',
    ),
    GrammarQuestion(
      id: 'q-nouns-proper',
      topicId: 'nouns-essentials',
      topicTitle: 'Nouns: Types, Plurals & Possessives',
      prompt: 'Pick the sentence with accurate proper noun capitalization:',
      sentenceWithBlank: 'Our trainer ____ will host the session on ____.',
      options: [
        'Rohan / friday',
        'rohan / Friday',
        'Rohan / Friday',
        'rohan / friday',
      ],
      correctIndex: 2,
      ruleExplanation:
          'Both personal names ("Rohan") and days of the week ("Friday") are proper nouns and must be capitalized.',
      commonTrap:
          'Capitalizing a person\'s name while forgetting days or months.',
      hint: 'Check both the person\'s name and the day of the week.',
    ),
    GrammarQuestion(
      id: 'q-pronouns-object',
      topicId: 'pronouns-clarity',
      topicTitle: 'Pronouns: Subject, Object & Possessive',
      prompt: 'Select the accurate pronoun after a preposition:',
      sentenceWithBlank: 'Please share the final draft with Priya and ____.',
      options: [
        'I',
        'me',
        'myself',
        'mine',
      ],
      correctIndex: 1,
      ruleExplanation:
          'After the preposition "with", use the object pronoun "me" ("with me", not "with I").',
      commonTrap:
          'Using "and I" at the end of a sentence even when it is the object of a preposition.',
      hint: 'Remove "Priya and" to hear what sounds right after "with".',
    ),
    GrammarQuestion(
      id: 'q-pronouns-its',
      topicId: 'pronouns-clarity',
      topicTitle: 'Pronouns: Subject, Object & Possessive',
      prompt: 'Choose between possessive "its" and contraction "it\'s":',
      sentenceWithBlank: 'The laptop updated ____ drivers, so ____ faster now.',
      options: [
        'it\'s / its',
        'its / it\'s',
        'its / its',
        'its\' / it\'s',
      ],
      correctIndex: 1,
      ruleExplanation:
          '"Its" shows ownership (drivers belonging to the laptop), while "it\'s" means "it is".',
      commonTrap:
          'Adding an apostrophe to possessive "its" because most nouns use \'s for ownership.',
      hint: 'Replace the second blank with "it is"—if it fits, use the apostrophe.',
    ),
    GrammarQuestion(
      id: 'q-verbs-did-base',
      topicId: 'verbs-foundations',
      topicTitle: 'Verbs: Action, Linking & Helping',
      prompt: 'Complete the past-tense question accurately:',
      sentenceWithBlank: 'Did the team ____ the updated schedule on time?',
      options: [
        'received',
        'receive',
        'receives',
        'receiving',
      ],
      correctIndex: 1,
      ruleExplanation:
          'Because "Did" already marks the past tense, the main verb stays in its base form ("receive").',
      commonTrap:
          'Putting both "Did" and a past "-ed" verb ("Did... received") in the same question.',
      hint: '"Did" already carries the past tense.',
    ),
    GrammarQuestion(
      id: 'q-verbs-linking',
      topicId: 'verbs-foundations',
      topicTitle: 'Verbs: Action, Linking & Helping',
      prompt: 'Pick the word that fits after the linking verb "looks":',
      sentenceWithBlank: 'Your summary looks ____ and easy to scan.',
      options: [
        'clearly',
        'clear',
        'clearness',
        'clearing',
      ],
      correctIndex: 1,
      ruleExplanation:
          'Linking verbs like "look", "seem", and "feel" connect the subject to an adjective ("clear"), not an adverb.',
      commonTrap:
          'Adding "-ly" after linking verbs as if they were action verbs.',
      hint: 'Test by replacing "looks" with "is".',
    ),
    GrammarQuestion(
      id: 'q-tenses-habit',
      topicId: 'tenses-core',
      topicTitle: 'Tenses: Present, Past & Future Basics',
      prompt: 'Choose the verb form for a weekly routine:',
      sentenceWithBlank: 'Our study group ____ every Wednesday evening.',
      options: [
        'meets',
        'is meeting',
        'will met',
        'have met',
      ],
      correctIndex: 0,
      ruleExplanation:
          'Regular habits marked by "every Wednesday" use Simple Present ("meets").',
      commonTrap:
          'Using Present Continuous ("is meeting") for a long-term recurring habit.',
      hint: 'Look at the routine cue "every Wednesday".',
    ),
    GrammarQuestion(
      id: 'q-tenses-future-base',
      topicId: 'tenses-core',
      topicTitle: 'Tenses: Present, Past & Future Basics',
      prompt: 'Select the accurate future plan:',
      sentenceWithBlank: 'They ____ the new module tomorrow morning.',
      options: [
        'will launched',
        'will launch',
        'launched tomorrow',
        'will launches',
      ],
      correctIndex: 1,
      ruleExplanation:
          'Always follow "will" with the base form of the verb ("will launch").',
      commonTrap:
          'Adding "-ed" or "-s" to the verb after "will".',
      hint: 'Keep the main verb in its simplest base form after "will".',
    ),
    GrammarQuestion(
      id: 'q-adjectives-ed-ing',
      topicId: 'adjectives-descriptive',
      topicTitle: 'Adjectives: Comparisons & -ed / -ing',
      prompt: 'Pick the adjective that describes how someone feels:',
      sentenceWithBlank: 'The learners felt ____ after solving all five challenges.',
      options: [
        'encouraging',
        'encouraged',
        'more encourageder',
        'encourage',
      ],
      correctIndex: 1,
      ruleExplanation:
          'Use "-ed" adjectives ("encouraged") to describe a person\'s feeling, and "-ing" for the thing causing it.',
      commonTrap:
          'Confusing "encouraging" (helpful/inspiring) with "encouraged" (how the person feels).',
      hint: 'The subject is "The learners" (people experiencing a feeling).',
    ),
    GrammarQuestion(
      id: 'q-adjectives-comparative',
      topicId: 'adjectives-descriptive',
      topicTitle: 'Adjectives: Comparisons & -ed / -ing',
      prompt: 'Choose the clean comparative phrasing:',
      sentenceWithBlank: 'Short sentences are often ____ than long paragraphs.',
      options: [
        'more clearer',
        'clearer',
        'most clear',
        'clearly',
      ],
      correctIndex: 1,
      ruleExplanation:
          '"Clear" is a short one-syllable adjective, so use "-er" ("clearer") without adding "more".',
      commonTrap:
          'Using double comparatives like "more clearer" or "more faster".',
      hint: 'Never combine "more" and "-er" on the same adjective.',
    ),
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
        'were having',
      ],
      correctIndex: 1,
      ruleExplanation:
          '"Everyone" is a singular pronoun, so it always pairs with the singular verb "has".',
      commonTrap:
          'Thinking "everyone" means many people and picking the plural verb "have".',
      hint: 'Focus on the word ending: every-ONE is singular.',
    ),
    GrammarQuestion(
      id: 'q-subject-prepositional-phrase',
      topicId: 'subject-verb-agreement',
      topicTitle: 'Subject-Verb Agreement',
      prompt: 'Match the verb to the true main subject:',
      sentenceWithBlank: 'The list of grammar tips ____ very helpful.',
      options: [
        'are',
        'is',
        'were',
        'have been',
      ],
      correctIndex: 1,
      ruleExplanation:
          'The main subject is singular ("The list"), not "tips" inside the phrase "of grammar tips".',
      commonTrap:
          'Matching the verb to the closest plural noun ("tips") instead of the subject ("list").',
      hint: 'Cross out "of grammar tips" mentally before picking the verb.',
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
        'no article',
      ],
      correctIndex: 1,
      ruleExplanation:
          'Because "honest" begins with a vowel sound (/ɒ/), it takes "an" rather than "a".',
      commonTrap:
          'Choosing "a" just because the word starts with the consonant letter "h".',
      hint: 'Say "honest" out loud—does it start with a vowel sound?',
    ),
    GrammarQuestion(
      id: 'q-article-university',
      topicId: 'articles-specificity',
      topicTitle: 'Articles: A, An, and The',
      prompt: 'Choose the right article based on opening sound:',
      sentenceWithBlank: 'She joined ____ university speaking club last month.',
      options: [
        'an',
        'a',
        'the an',
        'many',
      ],
      correctIndex: 1,
      ruleExplanation:
          '"University" begins with a "y" consonant sound (/juː/), so it takes "a".',
      commonTrap:
          'Using "an" simply because the spelling starts with the letter "u".',
      hint: '"University" sounds like "yoo-niversity" at the start.',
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
        'meets',
      ],
      correctIndex: 1,
      ruleExplanation:
          'Here, "to" is a preposition rather than an infinitive marker, so it must be followed by a gerund ("meeting") or noun.',
      commonTrap:
          'Learners often use "meet" because "to + base verb" feels familiar after verbs like "want to".',
      hint: 'After "look forward to", use a noun or an -ing form.',
    ),
    GrammarQuestion(
      id: 'q-prep-time',
      topicId: 'prepositions-precision',
      topicTitle: 'Prepositions: In, On, At & "To"',
      prompt: 'Select the exact prepositions for clock time and day:',
      sentenceWithBlank: 'Our speaking session begins ____ 4:00 PM ____ Tuesday.',
      options: [
        'in / on',
        'at / on',
        'on / at',
        'at / in',
      ],
      correctIndex: 1,
      ruleExplanation:
          'Use "at" for exact clock times ("at 4:00 PM") and "on" for days of the week ("on Tuesday").',
      commonTrap:
          'Mixing up "at" and "in" before clock times.',
      hint: 'AT = exact clock time, ON = specific day.',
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
        'few advices',
      ],
      correctIndex: 1,
      ruleExplanation:
          '"Advice" is uncountable in English, so it never takes "-s" or "a/an" directly.',
      commonTrap:
          'Adding "-s" ("advices") or using "an" before uncountable nouns like advice or information.',
      hint: 'Uncountable nouns never take "-s" or "a/an".',
    ),
    GrammarQuestion(
      id: 'q-uncountable-much-many',
      topicId: 'countable-uncountable',
      topicTitle: 'Countable vs. Uncountable Nouns',
      prompt: 'Choose the right quantifiers for questions and time:',
      sentenceWithBlank: 'We received ____ questions, though we had ____ time.',
      options: [
        'many / little',
        'much / few',
        'many / few',
        'much / little',
      ],
      correctIndex: 0,
      ruleExplanation:
          '"Questions" can be counted (many), while "time" in general is uncountable (little).',
      commonTrap:
          'Using "much" with plural countable nouns or "few" with uncountable nouns.',
      hint: 'Can you count "3 questions"? Yes -> "many".',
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
        'will finalize',
      ],
      correctIndex: 1,
      ruleExplanation:
          '"Yesterday afternoon" marks a finished time period, so Past Simple ("finalized") is required.',
      commonTrap:
          'Present Perfect ("has finalized") cannot be paired with a specific finished past time.',
      hint: '"Yesterday afternoon" is completely finished.',
    ),
    GrammarQuestion(
      id: 'q-present-perfect-since',
      topicId: 'tenses-perfect',
      topicTitle: 'Present Perfect vs. Past Simple',
      prompt: 'Complete the sentence with an ongoing time marker ("since"):',
      sentenceWithBlank: 'She ____ five communication drills since Monday.',
      options: [
        'completed',
        'has completed',
        'completes',
        'had complete',
      ],
      correctIndex: 1,
      ruleExplanation:
          '"Since Monday" connects the past to the present moment, which requires Present Perfect ("has completed").',
      commonTrap:
          'Using Past Simple ("completed") with "since + starting point".',
      hint: '"Since Monday" reaches all the way up to now.',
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
        'reviewed',
      ],
      correctIndex: 0,
      ruleExplanation:
          'The expression "Would you mind..." always takes a gerund (-ing verb) when asking someone to do something.',
      commonTrap:
          'Using an infinitive ("to review") instead of the -ing form after "mind".',
      hint: 'Look for the -ing verb form after "Would you mind".',
    ),
    GrammarQuestion(
      id: 'q-modal-base-verb',
      topicId: 'modals-tone',
      topicTitle: 'Modals & Polite Requests',
      prompt: 'Pick the clean verb phrasing after modal "should":',
      sentenceWithBlank: 'Every presenter should ____ their opening line twice.',
      options: [
        'to practice',
        'practice',
        'practices',
        'practicing',
      ],
      correctIndex: 1,
      ruleExplanation:
          'Modal verbs like "should", "could", and "must" are followed directly by the base verb without "to" or "-s".',
      commonTrap:
          'Inserting "to" after a modal ("should to practice").',
      hint: 'Modal + bare base verb (no "to", no "-s").',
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
        'arriving',
      ],
      correctIndex: 1,
      ruleExplanation:
          'In a real future conditional, use Present Simple ("arrives") in the "if" clause and "will" in the result clause.',
      commonTrap:
          'Putting "will" inside both clauses ("If she will arrive...").',
      hint: 'Leave "will" for the main result clause, not the "if" clause.',
    ),
    GrammarQuestion(
      id: 'q-second-conditional',
      topicId: 'conditionals-if',
      topicTitle: 'Conditionals (If-Clauses)',
      prompt: 'Choose the right verb for an imaginary what-if situation:',
      sentenceWithBlank: 'If I ____ fluent in three languages, I would travel widely.',
      options: [
        'am',
        'were',
        'will be',
        'have been',
      ],
      correctIndex: 1,
      ruleExplanation:
          'In the Second Conditional (imaginary present), use Past Simple ("were") after "if" with "would" in the result.',
      commonTrap:
          'Mixing Present Simple ("am") with "would".',
      hint: 'Imaginary situations pair past form ("were") with "would".',
    ),
    GrammarQuestion(
      id: 'q-parallel-list',
      topicId: 'active-passive-parallel',
      topicTitle: 'Active Voice & Parallel Structure',
      prompt: 'Keep the sentence balanced with parallel structure:',
      sentenceWithBlank:
          'Good speakers listen carefully, speak clearly, and ____ questions warmly.',
      options: [
        'answering',
        'to answer',
        'answer',
        'answered',
      ],
      correctIndex: 2,
      ruleExplanation:
          'Because the first two verbs are base present forms ("listen", "speak"), the third must also be "answer".',
      commonTrap:
          'Switching to "-ing" or "to + verb" on the final item of a list.',
      hint: 'Match the pattern: listen..., speak..., and ____.',
    ),
    GrammarQuestion(
      id: 'q-active-direct',
      topicId: 'active-passive-parallel',
      topicTitle: 'Active Voice & Parallel Structure',
      prompt: 'Pick the clearest active-voice update for a team email:',
      sentenceWithBlank: 'Which sentence clearly names who owns the next step?',
      options: [
        'The client deck will be updated by Friday.',
        'Ananya will update the client deck by Friday.',
        'Updating of the client deck has been scheduled.',
        'A deck update is being considered around Friday.',
      ],
      correctIndex: 1,
      ruleExplanation:
          'Active voice ("Ananya will update...") states the actor up front so ownership is unmistakable.',
      commonTrap:
          'Using passive voice in action items, leaving readers unsure who is responsible.',
      hint: 'Look for the sentence that starts with the person taking action.',
    ),
  ];
}

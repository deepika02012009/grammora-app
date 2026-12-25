const TOPICS = [
  {
    id: 'nouns-essentials',
    title: 'Nouns: Types, Plurals & Possessives',
    category: 'Nouns',
    level: 'beginner',
  },
  {
    id: 'pronouns-clarity',
    title: 'Pronouns: Subject, Object & Possessive',
    category: 'Pronouns',
    level: 'beginner',
  },
  {
    id: 'verbs-foundations',
    title: 'Verbs: Action, Linking & Helping',
    category: 'Verbs',
    level: 'beginner',
  },
  {
    id: 'tenses-core',
    title: 'Tenses: Present, Past & Future Basics',
    category: 'Verb Tenses',
    level: 'beginner',
  },
  {
    id: 'adjectives-descriptive',
    title: 'Adjectives: Comparisons & -ed / -ing',
    category: 'Adjectives',
    level: 'beginner',
  },
  {
    id: 'subject-verb-agreement',
    title: 'Subject-Verb Agreement',
    category: 'Sentence Basics',
    level: 'beginner',
  },
  {
    id: 'articles-specificity',
    title: 'Articles: A, An, and The',
    category: 'Articles',
    level: 'beginner',
  },
  {
    id: 'prepositions-precision',
    title: 'Prepositions: In, On, At & "To"',
    category: 'Prepositions',
    level: 'beginner',
  },
  {
    id: 'countable-uncountable',
    title: 'Countable vs. Uncountable Nouns',
    category: 'Nouns',
    level: 'beginner',
  },
  {
    id: 'tenses-perfect',
    title: 'Present Perfect vs. Past Simple',
    category: 'Verb Tenses',
    level: 'intermediate',
  },
  {
    id: 'modals-tone',
    title: 'Modals & Polite Requests',
    category: 'Clauses & Modals',
    level: 'intermediate',
  },
  {
    id: 'conditionals-if',
    title: 'Conditionals (If-Clauses)',
    category: 'Conditionals',
    level: 'intermediate',
  },
  {
    id: 'active-passive-parallel',
    title: 'Active Voice & Parallel Structure',
    category: 'Style & Clarity',
    level: 'advanced',
  },
];

const QUESTIONS = [
  {
    id: 'q-nouns-possessive',
    topicId: 'nouns-essentials',
    topicTitle: 'Nouns: Types, Plurals & Possessives',
    prompt: 'Choose the accurate possessive noun:',
    sentenceWithBlank: 'We reviewed the ____ notes before the presentation.',
    options: ['speakers notes', "speaker's", "speaker's'", "speakers's"],
    correctIndex: 1,
    ruleExplanation:
      'Use an apostrophe + s ("speaker\'s") to show that the notes belong to one speaker.',
  },
  {
    id: 'q-pronouns-object',
    topicId: 'pronouns-clarity',
    topicTitle: 'Pronouns: Subject, Object & Possessive',
    prompt: 'Select the accurate pronoun after a preposition:',
    sentenceWithBlank: 'Please share the final draft with Priya and ____.',
    options: ['I', 'me', 'myself', 'mine'],
    correctIndex: 1,
    ruleExplanation:
      'After the preposition "with", use the object pronoun "me" ("with me", not "with I").',
  },
  {
    id: 'q-verbs-did-base',
    topicId: 'verbs-foundations',
    topicTitle: 'Verbs: Action, Linking & Helping',
    prompt: 'Complete the past-tense question accurately:',
    sentenceWithBlank: 'Did the team ____ the updated schedule on time?',
    options: ['received', 'receive', 'receives', 'receiving'],
    correctIndex: 1,
    ruleExplanation:
      'Because "Did" already marks the past tense, the main verb stays in its base form ("receive").',
  },
  {
    id: 'q-tenses-habit',
    topicId: 'tenses-core',
    topicTitle: 'Tenses: Present, Past & Future Basics',
    prompt: 'Choose the verb form for a weekly routine:',
    sentenceWithBlank: 'Our study group ____ every Wednesday evening.',
    options: ['meets', 'is meeting', 'will met', 'have met'],
    correctIndex: 0,
    ruleExplanation:
      'Regular habits marked by "every Wednesday" use Simple Present ("meets").',
  },
  {
    id: 'q-adjectives-ed-ing',
    topicId: 'adjectives-descriptive',
    topicTitle: 'Adjectives: Comparisons & -ed / -ing',
    prompt: 'Pick the adjective that describes how someone feels:',
    sentenceWithBlank:
      'The learners felt ____ after solving all five challenges.',
    options: ['encouraging', 'encouraged', 'more encourageder', 'encourage'],
    correctIndex: 1,
    ruleExplanation:
      'Use "-ed" adjectives ("encouraged") to describe a person\'s feeling.',
  },
  {
    id: 'q-subject-everyone',
    topicId: 'subject-verb-agreement',
    topicTitle: 'Subject-Verb Agreement',
    prompt: 'Choose the verb that agrees with "everyone":',
    sentenceWithBlank: 'Everyone in the workshop ____ a workbook.',
    options: ['have', 'has', 'are having', 'were having'],
    correctIndex: 1,
    ruleExplanation:
      '"Everyone" is a singular pronoun, so it always pairs with the singular verb "has".',
  },
  {
    id: 'q-article-sound',
    topicId: 'articles-specificity',
    topicTitle: 'Articles: A, An, and The',
    prompt: 'Pick the accurate article before a silent-h noun:',
    sentenceWithBlank: 'Please give me ____ honest assessment of the draft.',
    options: ['a', 'an', 'the', 'no article'],
    correctIndex: 1,
    ruleExplanation:
      'Because "honest" begins with a vowel sound (/ɒ/), it takes "an" rather than "a".',
  },
  {
    id: 'q-look-forward',
    topicId: 'prepositions-precision',
    topicTitle: 'Prepositions: In, On, At & "To"',
    prompt: 'Select the natural, grammatically accurate closing line:',
    sentenceWithBlank: 'I look forward to ____ with you next Monday.',
    options: ['meet', 'meeting', 'met', 'meets'],
    correctIndex: 1,
    ruleExplanation:
      'Here, "to" is a preposition rather than an infinitive marker, so it must be followed by a gerund ("meeting").',
  },
  {
    id: 'q-past-marker',
    topicId: 'tenses-perfect',
    topicTitle: 'Present Perfect vs. Past Simple',
    prompt: 'Choose the verb form that fits the time marker:',
    sentenceWithBlank:
      'Our team ____ the client proposal yesterday afternoon.',
    options: ['has finalized', 'finalized', 'have finalized', 'will finalize'],
    correctIndex: 1,
    ruleExplanation:
      '"Yesterday afternoon" marks a finished time period, so Past Simple ("finalized") is required.',
  },
  {
    id: 'q-polite-mind',
    topicId: 'modals-tone',
    topicTitle: 'Modals & Polite Requests',
    prompt: 'Complete the polite workplace request:',
    sentenceWithBlank: 'Would you mind ____ the slides before our call?',
    options: ['reviewing', 'to review', 'review', 'reviewed'],
    correctIndex: 0,
    ruleExplanation:
      'The expression "Would you mind..." always takes a gerund (-ing verb).',
  },
];

const COMMUNICATION_SCENARIOS = [
  { id: 'comm-deadline-extension', title: 'Requesting a Timeline Adjustment', context: 'Workplace Email' },
  { id: 'comm-clarify-meeting', title: 'Asking Someone to Repeat Politely', context: 'Live Conversation' },
  { id: 'comm-disagree-respectfully', title: 'Sharing a Different Viewpoint', context: 'Team Discussion' },
  { id: 'comm-interview-intro', title: 'Introducing Yourself in an Interview', context: 'Job Interview' },
  { id: 'comm-polite-followup', title: 'Following Up After No Reply', context: 'Workplace Email' },
  { id: 'comm-peer-feedback', title: 'Giving Warm, Actionable Feedback', context: 'Team Discussion' },
  { id: 'comm-own-mistake', title: 'Handling a Mistake Professionally', context: 'Live Conversation' },
];

const VOCABULARY_WORDS = [
  { id: 'vocab-clarify', word: 'Clarify', partOfSpeech: 'Verb' },
  { id: 'vocab-relevant', word: 'Relevant', partOfSpeech: 'Adjective' },
  { id: 'vocab-collaborate', word: 'Collaborate', partOfSpeech: 'Verb' },
  { id: 'vocab-confirm', word: 'Confirm', partOfSpeech: 'Verb' },
  { id: 'vocab-summary', word: 'Summary', partOfSpeech: 'Noun' },
  { id: 'vocab-concise', word: 'Concise', partOfSpeech: 'Adjective' },
  { id: 'vocab-acknowledge', word: 'Acknowledge', partOfSpeech: 'Verb' },
  { id: 'vocab-constructive', word: 'Constructive', partOfSpeech: 'Adjective' },
  { id: 'vocab-empathy', word: 'Empathy', partOfSpeech: 'Noun' },
  { id: 'vocab-proactive', word: 'Proactive', partOfSpeech: 'Adjective' },
  { id: 'vocab-articulate', word: 'Articulate', partOfSpeech: 'Adjective' },
  { id: 'vocab-nuance', word: 'Nuance', partOfSpeech: 'Noun' },
];

const WRITING_PROMPTS = [
  { id: 'write-followup-email', title: 'Polite Follow-Up Email', contextTag: 'Workplace Email' },
  { id: 'write-daily-standup', title: 'Clear Daily Update', contextTag: 'Team Stand-Up' },
  { id: 'write-feedback-note', title: 'Constructive Peer Feedback', contextTag: 'Peer Review' },
  { id: 'write-meeting-request', title: 'Scheduling a Quick Call', contextTag: 'Calendar & Scheduling' },
  { id: 'write-self-intro', title: 'Confident Short Bio', contextTag: 'Networking & Interviews' },
];

function getDailyChallengeQuestions(dateKey) {
  const parts = String(dateKey || '').split('-').map(Number);
  const targetDate =
    parts.length === 3 && !parts.some(Number.isNaN)
      ? new Date(Date.UTC(parts[0], parts[1] - 1, parts[2]))
      : new Date();
  const baseDate = Date.UTC(2026, 0, 1);
  const daySeed = Math.abs(
    Math.floor((targetDate.getTime() - baseDate) / 86400000)
  );
  const start = (daySeed * 3) % QUESTIONS.length;
  const selected = [];
  const seenTopics = new Set();
  for (let offset = 0; offset < QUESTIONS.length; offset++) {
    const q = QUESTIONS[(start + offset) % QUESTIONS.length];
    if (!seenTopics.has(q.topicId)) {
      seenTopics.add(q.topicId);
      selected.push(q);
      if (selected.length === 5) break;
    }
  }
  return selected;
}

module.exports = {
  TOPICS,
  QUESTIONS,
  COMMUNICATION_SCENARIOS,
  VOCABULARY_WORDS,
  WRITING_PROMPTS,
  getDailyChallengeQuestions,
};

import 'grammar_models.dart';

/// Whether a vocabulary drill asks for a similar or opposite word.
enum WordRelationType {
  synonym('Synonym'),
  antonym('Antonym');

  const WordRelationType(this.label);
  final String label;
}

/// An offline vocabulary entry with meanings, examples, synonyms, and antonyms.
class VocabularyWord {
  const VocabularyWord({
    required this.id,
    required this.word,
    required this.pronunciation,
    required this.partOfSpeech,
    required this.level,
    required this.meaning,
    required this.examples,
    required this.synonyms,
    required this.antonyms,
    required this.usageTip,
  });

  final String id;
  final String word;
  final String pronunciation;
  final String partOfSpeech;
  final GrammarLevel level;
  final String meaning;
  final List<String> examples;
  final List<String> synonyms;
  final List<String> antonyms;
  final String usageTip;
}

/// An interactive synonym or antonym practice question with rationale.
class WordPairChallenge {
  const WordPairChallenge({
    required this.id,
    required this.targetWord,
    required this.relationType,
    required this.contextSentence,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String id;
  final String targetWord;
  final WordRelationType relationType;
  final String contextSentence;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  String get correctChoice => options[correctIndex];
}

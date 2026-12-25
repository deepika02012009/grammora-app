import 'grammar_models.dart';

/// Identifies whether a vocabulary drill targets a synonym or an antonym.
enum WordRelationType {
  synonym('Synonym'),
  antonym('Antonym');

  const WordRelationType(this.label);
  final String label;
}

/// Interactive challenge for practicing word synonyms and antonyms.
class SynonymAntonymChallenge {
  const SynonymAntonymChallenge({
    required this.id,
    required this.word,
    required this.relationType,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String id;
  final String word;
  final WordRelationType relationType;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  String get correctChoice => options[correctIndex];
}

/// An offline vocabulary entry with meaning, examples, synonyms, and antonyms.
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

import 'grammar_models.dart';

/// An offline vocabulary entry with simple meaning, examples, and usage tips.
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
  final String usageTip;
}

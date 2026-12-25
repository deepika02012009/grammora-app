import 'package:flutter/material.dart';

import '../models/vocabulary_models.dart';
import '../state/grammora_controller.dart';
import '../theme/app_theme.dart';

enum _VocabMode { words, synonymsAntonyms }

enum _VocabFilter { all, saved, verb, noun, adjective }

/// Vocabulary section with meanings, examples, synonyms, antonyms, and drills.
class VocabularyScreen extends StatefulWidget {
  const VocabularyScreen({
    super.key,
    required this.controller,
  });

  final GrammoraController controller;

  @override
  State<VocabularyScreen> createState() => _VocabularyScreenState();
}

class _VocabularyScreenState extends State<VocabularyScreen> {
  final _searchController = TextEditingController();
  _VocabMode _mode = _VocabMode.words;
  _VocabFilter _filter = _VocabFilter.all;
  String _query = '';

  WordRelationType? _relationFilter;
  int _challengeIndex = 0;
  int? _selectedOptionIndex;
  int _practiceCorrect = 0;
  int _practiceTotal = 0;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<VocabularyWord> _filteredWords() {
    final normalized = _query.trim().toLowerCase();
    return widget.controller.vocabularyWords.where((entry) {
      switch (_filter) {
        case _VocabFilter.all:
          break;
        case _VocabFilter.saved:
          if (!widget.controller.isWordSaved(entry.id)) return false;
        case _VocabFilter.verb:
          if (entry.partOfSpeech != 'Verb') return false;
        case _VocabFilter.noun:
          if (entry.partOfSpeech != 'Noun') return false;
        case _VocabFilter.adjective:
          if (entry.partOfSpeech != 'Adjective') return false;
      }
      if (normalized.isEmpty) return true;
      return entry.word.toLowerCase().contains(normalized) ||
          entry.meaning.toLowerCase().contains(normalized) ||
          entry.synonyms.any((s) => s.toLowerCase().contains(normalized)) ||
          entry.antonyms.any((a) => a.toLowerCase().contains(normalized)) ||
          entry.examples.any((e) => e.toLowerCase().contains(normalized));
    }).toList();
  }

  List<WordPairChallenge> _filteredChallenges() {
    final all = widget.controller.wordPairChallenges;
    if (_relationFilter == null) return all;
    return all.where((c) => c.relationType == _relationFilter).toList();
  }

  Future<void> _pickChallengeOption(
    WordPairChallenge challenge,
    int optionIndex,
  ) async {
    if (_selectedOptionIndex != null) return;
    final isRight = optionIndex == challenge.correctIndex;
    setState(() {
      _selectedOptionIndex = optionIndex;
      _practiceTotal++;
      if (isRight) _practiceCorrect++;
    });
    await widget.controller.recordVocabularyDecision(
      challenge: challenge,
      selectedOptionIndex: optionIndex,
    );
  }

  void _nextChallenge(int listLength) {
    setState(() {
      _challengeIndex = (_challengeIndex + 1) % listLength;
      _selectedOptionIndex = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = theme.extension<GrammoraSemanticColors>()!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Vocabulary Builder'),
      ),
      body: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          final words = _filteredWords();
          final featured = widget.controller.featuredVocabularyWord;
          final savedCount = widget.controller.savedVocabularyIds.length;
          final challenges = _filteredChallenges();
          final currentChallenge = challenges[_challengeIndex % challenges.length];

          return SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                  children: [
                    SegmentedButton<_VocabMode>(
                      segments: const [
                        ButtonSegment<_VocabMode>(
                          value: _VocabMode.words,
                          label: Text('Word Bank'),
                          icon: Icon(Icons.menu_book_rounded),
                        ),
                        ButtonSegment<_VocabMode>(
                          value: _VocabMode.synonymsAntonyms,
                          label: Text('Synonyms & Antonyms'),
                          icon: Icon(Icons.compare_arrows_rounded),
                        ),
                      ],
                      selected: {_mode},
                      onSelectionChanged: (selection) => setState(() {
                        _mode = selection.first;
                      }),
                    ),
                    const SizedBox(height: 16),
                    if (_mode == _VocabMode.words) ...[
                      _FeaturedWordBanner(
                        word: featured,
                        isSaved: widget.controller.isWordSaved(featured.id),
                        onToggleSave: () => widget.controller
                            .toggleSavedVocabulary(featured.id),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        key: const ValueKey('vocab-search-field'),
                        controller: _searchController,
                        onChanged: (value) => setState(() => _query = value),
                        decoration: InputDecoration(
                          hintText:
                              'Search words, meanings, synonyms, or antonyms...',
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon: _query.isEmpty
                              ? null
                              : IconButton(
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _query = '');
                                  },
                                  icon: const Icon(Icons.close_rounded),
                                ),
                          filled: true,
                          fillColor: scheme.surfaceContainerLow,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(color: scheme.outlineVariant),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(color: scheme.outlineVariant),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _VocabChip(
                              label:
                                  'All (${widget.controller.vocabularyWords.length})',
                              selected: _filter == _VocabFilter.all,
                              onSelected: () =>
                                  setState(() => _filter = _VocabFilter.all),
                            ),
                            _VocabChip(
                              label: 'Saved ($savedCount)',
                              selected: _filter == _VocabFilter.saved,
                              onSelected: () =>
                                  setState(() => _filter = _VocabFilter.saved),
                            ),
                            _VocabChip(
                              label: 'Verb',
                              selected: _filter == _VocabFilter.verb,
                              onSelected: () =>
                                  setState(() => _filter = _VocabFilter.verb),
                            ),
                            _VocabChip(
                              label: 'Noun',
                              selected: _filter == _VocabFilter.noun,
                              onSelected: () =>
                                  setState(() => _filter = _VocabFilter.noun),
                            ),
                            _VocabChip(
                              label: 'Adjective',
                              selected: _filter == _VocabFilter.adjective,
                              onSelected: () => setState(
                                () => _filter = _VocabFilter.adjective,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (words.isEmpty)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Text(
                              'No vocabulary words match your current filter.',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        )
                      else
                        ...words.map(
                          (entry) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _VocabularyWordCard(
                              entry: entry,
                              isSaved: widget.controller.isWordSaved(entry.id),
                              onToggleSave: () => widget.controller
                                  .toggleSavedVocabulary(entry.id),
                            ),
                          ),
                        ),
                    ] else ...[
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ChoiceChip(
                            label: const Text('All Pairs'),
                            selected: _relationFilter == null,
                            onSelected: (_) => setState(() {
                              _relationFilter = null;
                              _challengeIndex = 0;
                              _selectedOptionIndex = null;
                            }),
                          ),
                          ChoiceChip(
                            label: const Text('Synonyms Only'),
                            selected:
                                _relationFilter == WordRelationType.synonym,
                            onSelected: (_) => setState(() {
                              _relationFilter = WordRelationType.synonym;
                              _challengeIndex = 0;
                              _selectedOptionIndex = null;
                            }),
                          ),
                          ChoiceChip(
                            label: const Text('Antonyms Only'),
                            selected:
                                _relationFilter == WordRelationType.antonym,
                            onSelected: (_) => setState(() {
                              _relationFilter = WordRelationType.antonym;
                              _challengeIndex = 0;
                              _selectedOptionIndex = null;
                            }),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _WordPairChallengeCard(
                        challenge: currentChallenge,
                        selectedOptionIndex: _selectedOptionIndex,
                        practiceCorrect: _practiceCorrect,
                        practiceTotal: _practiceTotal,
                        semantic: semantic,
                        onSelectOption: (idx) =>
                            _pickChallengeOption(currentChallenge, idx),
                        onNext: () => _nextChallenge(challenges.length),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Synonyms & Antonyms Reference',
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: 10),
                      ...widget.controller.vocabularyWords.map(
                        (entry) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _SynonymAntonymReferenceCard(entry: entry),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _VocabChip extends StatelessWidget {
  const _VocabChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onSelected(),
      ),
    );
  }
}

class _FeaturedWordBanner extends StatelessWidget {
  const _FeaturedWordBanner({
    required this.word,
    required this.isSaved,
    required this.onToggleSave,
  });

  final VocabularyWord word;
  final bool isSaved;
  final VoidCallback onToggleSave;

  @override
  Widget build(BuildContext context) {
    final semantic = Theme.of(context).extension<GrammoraSemanticColors>()!;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [semantic.heroStart, semantic.heroEnd],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(42),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'WORD SPOTLIGHT • ${word.partOfSpeech.toUpperCase()}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: onToggleSave,
                tooltip: isSaved ? 'Remove from saved' : 'Save word',
                icon: Icon(
                  isSaved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                word.word,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                word.pronunciation,
                style: TextStyle(
                  color: Colors.white.withAlpha(210),
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            word.meaning,
            style: TextStyle(
              color: Colors.white.withAlpha(240),
              fontSize: 14,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(28),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Example: "${word.examples.first}"',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '≈ ${word.synonyms.first}   •   ≠ ${word.antonyms.first}',
                  style: TextStyle(
                    color: Colors.white.withAlpha(225),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VocabularyWordCard extends StatelessWidget {
  const _VocabularyWordCard({
    required this.entry,
    required this.isSaved,
    required this.onToggleSave,
  });

  final VocabularyWord entry;
  final bool isSaved;
  final VoidCallback onToggleSave;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = theme.extension<GrammoraSemanticColors>()!;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      Text(
                        entry.word,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        entry.pronunciation,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.primaryContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          entry.partOfSpeech,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: scheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.secondaryContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          entry.level.label,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: scheme.onSecondaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: onToggleSave,
                  tooltip: isSaved ? 'Remove bookmark' : 'Bookmark word',
                  icon: Icon(
                    isSaved
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    color:
                        isSaved ? scheme.primary : scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              entry.meaning,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Examples',
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            ...entry.examples.map(
              (example) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: semantic.successContainer.withAlpha(110),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '• $example',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            _RelationTagRow(
              label: 'Synonyms:',
              items: entry.synonyms,
              background: scheme.primaryContainer.withAlpha(150),
              foreground: scheme.onPrimaryContainer,
            ),
            const SizedBox(height: 6),
            _RelationTagRow(
              label: 'Antonyms:',
              items: entry.antonyms,
              background: scheme.errorContainer.withAlpha(150),
              foreground: scheme.onErrorContainer,
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: semantic.warningContainer.withAlpha(135),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.lightbulb_outline_rounded,
                    size: 16,
                    color: semantic.warning,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      entry.usageTip,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RelationTagRow extends StatelessWidget {
  const _RelationTagRow({
    required this.label,
    required this.items,
    required this.background,
    required this.foreground,
  });

  final String label;
  final List<String> items;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w700,
          ),
        ),
        ...items.map(
          (item) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              item,
              style: theme.textTheme.labelSmall?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _WordPairChallengeCard extends StatelessWidget {
  const _WordPairChallengeCard({
    required this.challenge,
    required this.selectedOptionIndex,
    required this.practiceCorrect,
    required this.practiceTotal,
    required this.semantic,
    required this.onSelectOption,
    required this.onNext,
  });

  final WordPairChallenge challenge;
  final int? selectedOptionIndex;
  final int practiceCorrect;
  final int practiceTotal;
  final GrammoraSemanticColors semantic;
  final ValueChanged<int> onSelectOption;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isSynonym = challenge.relationType == WordRelationType.synonym;
    final hasAnswered = selectedOptionIndex != null;
    final isCorrect = selectedOptionIndex == challenge.correctIndex;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isSynonym
                        ? semantic.successContainer
                        : semantic.warningContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    isSynonym
                        ? 'Find the Synonym (Similar)'
                        : 'Find the Antonym (Opposite)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isSynonym ? semantic.success : semantic.warning,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  'Score: $practiceCorrect/$practiceTotal',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Target Word: ${challenge.targetWord}',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              challenge.contextSentence,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: List.generate(challenge.options.length, (idx) {
                final isSelected = selectedOptionIndex == idx;
                final isRight = idx == challenge.correctIndex;
                return ChoiceChip(
                  label: Text(challenge.options[idx]),
                  selected: isSelected,
                  onSelected: hasAnswered ? null : (_) => onSelectOption(idx),
                  selectedColor: isRight
                      ? semantic.successContainer
                      : scheme.errorContainer,
                );
              }),
            ),
            if (hasAnswered) ...[
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isCorrect
                      ? semantic.successContainer.withAlpha(140)
                      : semantic.warningContainer.withAlpha(150),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isCorrect
                          ? 'Spot on! Saved to your Journal.'
                          : 'Close! Best match: "${challenge.correctChoice}"',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color:
                            isCorrect ? semantic.success : semantic.warning,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(challenge.explanation, style: theme.textTheme.bodySmall),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        key: const ValueKey('vocab-next-challenge'),
                        onPressed: onNext,
                        icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                        label: const Text('Next Pair'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SynonymAntonymReferenceCard extends StatelessWidget {
  const _SynonymAntonymReferenceCard({required this.entry});

  final VocabularyWord entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = theme.extension<GrammoraSemanticColors>()!;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  entry.word,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  entry.partOfSpeech,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    '≈ ${entry.synonyms.join(', ')}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: semantic.success,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '≠ ${entry.antonyms.join(', ')}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

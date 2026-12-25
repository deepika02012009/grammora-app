import 'package:flutter/material.dart';

import '../models/vocabulary_models.dart';
import '../state/grammora_controller.dart';
import '../theme/app_theme.dart';

enum _VocabFilter { all, saved, verb, noun, adjective }

/// Dedicated vocabulary section with meanings, examples, synonyms, and saved words.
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
  _VocabFilter _filter = _VocabFilter.all;
  String _query = '';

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
          entry.examples.any((e) => e.toLowerCase().contains(normalized));
    }).toList();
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

          return SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                  children: [
                    _FeaturedWordBanner(
                      word: featured,
                      isSaved: widget.controller.isWordSaved(featured.id),
                      semantic: semantic,
                      onToggleSave: () =>
                          widget.controller.toggleSavedVocabulary(featured.id),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      key: const ValueKey('vocab-search-field'),
                      controller: _searchController,
                      onChanged: (value) => setState(() => _query = value),
                      decoration: InputDecoration(
                        hintText: 'Search words, meanings, or synonyms...',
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
                            label: 'All (${widget.controller.vocabularyWords.length})',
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
    required this.semantic,
    required this.onToggleSave,
  });

  final VocabularyWord word;
  final bool isSaved;
  final GrammoraSemanticColors semantic;
  final VoidCallback onToggleSave;

  @override
  Widget build(BuildContext context) {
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
            child: Text(
              'Example: "${word.examples.first}"',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontStyle: FontStyle.italic,
              ),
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
            Wrap(
              spacing: 6,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'Synonyms:',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                ...entry.synonyms.map(
                  (synonym) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      synonym,
                      style: theme.textTheme.labelSmall,
                    ),
                  ),
                ),
              ],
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

import 'package:flutter/material.dart';

import '../models/writing_models.dart';
import '../state/grammora_controller.dart';
import '../theme/app_theme.dart';

enum _WritingMode { sentenceBuilder, writingPractice }

/// Interactive sentence formation and guided English writing lab.
class WritingLabScreen extends StatefulWidget {
  const WritingLabScreen({
    super.key,
    required this.controller,
  });

  final GrammoraController controller;

  @override
  State<WritingLabScreen> createState() => _WritingLabScreenState();
}

class _WritingLabScreenState extends State<WritingLabScreen> {
  final _writingController = TextEditingController();
  _WritingMode _mode = _WritingMode.sentenceBuilder;

  int _builderIndex = 0;
  final List<int> _chosenTokenIndices = [];
  bool _builderChecked = false;
  bool _builderCorrect = false;
  bool _showBuilderHint = false;

  int _promptIndex = 0;
  bool _showSampleResponse = false;
  String? _savedBanner;

  @override
  void dispose() {
    _writingController.dispose();
    super.dispose();
  }

  SentenceBuilderPrompt get _currentBuilder =>
      widget.controller.sentenceBuilders[_builderIndex];

  WritingActivityPrompt get _currentPrompt =>
      widget.controller.writingPrompts[_promptIndex];

  String _builtSentenceText() {
    return _chosenTokenIndices
        .map((i) => _currentBuilder.scrambledTokens[i])
        .join(' ');
  }

  void _toggleToken(int tokenIndex) {
    if (_builderChecked) return;
    setState(() {
      if (_chosenTokenIndices.contains(tokenIndex)) {
        _chosenTokenIndices.remove(tokenIndex);
      } else {
        _chosenTokenIndices.add(tokenIndex);
      }
    });
  }

  Future<void> _checkSentence() async {
    final built = _builtSentenceText();
    final isCorrect = built == _currentBuilder.expectedSentence;
    setState(() {
      _builderChecked = true;
      _builderCorrect = isCorrect;
    });
    await widget.controller.recordSentenceFormationDecision(
      prompt: _currentBuilder,
      builtSentence: built,
      isCorrect: isCorrect,
    );
  }

  void _resetBuilder({bool advance = false}) {
    setState(() {
      if (advance) {
        _builderIndex =
            (_builderIndex + 1) % widget.controller.sentenceBuilders.length;
      }
      _chosenTokenIndices.clear();
      _builderChecked = false;
      _builderCorrect = false;
      _showBuilderHint = false;
    });
  }

  int _countWords(String text) {
    return text
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .length;
  }

  Future<void> _saveWriting() async {
    final text = _writingController.text.trim();
    if (_countWords(text) < 4) {
      setState(() {
        _savedBanner = 'Write at least 4 words before saving your draft.';
      });
      return;
    }

    await widget.controller.saveWritingSubmission(
      prompt: _currentPrompt,
      responseText: text,
    );
    if (!mounted) return;
    setState(() {
      _writingController.clear();
      _savedBanner =
          'Saved to My Writing Entries & Learning Journal!';
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = theme.extension<GrammoraSemanticColors>()!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sentence & Writing Lab'),
      ),
      body: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          return SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                  children: [
                    SegmentedButton<_WritingMode>(
                      segments: const [
                        ButtonSegment<_WritingMode>(
                          value: _WritingMode.sentenceBuilder,
                          label: Text('Sentence Formation'),
                          icon: Icon(Icons.view_week_outlined),
                        ),
                        ButtonSegment<_WritingMode>(
                          value: _WritingMode.writingPractice,
                          label: Text('Writing Practice'),
                          icon: Icon(Icons.edit_note_rounded),
                        ),
                      ],
                      selected: {_mode},
                      onSelectionChanged: (selection) => setState(() {
                        _mode = selection.first;
                      }),
                    ),
                    const SizedBox(height: 16),
                    if (_mode == _WritingMode.sentenceBuilder)
                      _buildSentenceFormationSection(theme, scheme, semantic)
                    else
                      _buildWritingPracticeSection(theme, scheme, semantic),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSentenceFormationSection(
    ThemeData theme,
    ColorScheme scheme,
    GrammoraSemanticColors semantic,
  ) {
    final builder = _currentBuilder;
    final allTokensUsed =
        _chosenTokenIndices.length == builder.scrambledTokens.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        builder.grammarFocus,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'Puzzle ${_builderIndex + 1} of ${widget.controller.sentenceBuilders.length}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  builder.title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  builder.instruction,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Your Sentence',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(minHeight: 72),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: _builderChecked
                          ? (_builderCorrect ? semantic.success : scheme.error)
                          : scheme.outlineVariant,
                      width: _builderChecked ? 1.6 : 1,
                    ),
                  ),
                  child: _chosenTokenIndices.isEmpty
                      ? Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Tap words below in grammatical order...',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        )
                      : Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _chosenTokenIndices
                              .map(
                                (tokenIndex) => ActionChip(
                                  label: Text(
                                    builder.scrambledTokens[tokenIndex],
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  onPressed: () => _toggleToken(tokenIndex),
                                ),
                              )
                              .toList(),
                        ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Word Bank',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: List.generate(builder.scrambledTokens.length, (idx) {
                    final used = _chosenTokenIndices.contains(idx);
                    return ActionChip(
                      key: ValueKey('sb-token-$idx'),
                      label: Text(builder.scrambledTokens[idx]),
                      onPressed:
                          used || _builderChecked ? null : () => _toggleToken(idx),
                    );
                  }),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    TextButton.icon(
                      key: const ValueKey('sb-hint-btn'),
                      onPressed: () =>
                          setState(() => _showBuilderHint = !_showBuilderHint),
                      icon: const Icon(Icons.lightbulb_outline_rounded, size: 18),
                      label: Text(_showBuilderHint ? 'Hide Hint' : 'Hint'),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: _chosenTokenIndices.isEmpty || _builderChecked
                          ? null
                          : () => _resetBuilder(),
                      child: const Text('Clear'),
                    ),
                  ],
                ),
                if (_showBuilderHint)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: semantic.warningContainer.withAlpha(140),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Hint: ${builder.hint}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                if (!_builderChecked)
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      key: const ValueKey('sb-check-btn'),
                      onPressed: allTokensUsed ? _checkSentence : null,
                      child: const Text('Check Sentence'),
                    ),
                  )
                else ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: _builderCorrect
                          ? semantic.successContainer.withAlpha(145)
                          : semantic.warningContainer.withAlpha(155),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _builderCorrect
                              ? 'Well structured! Saved to your Journal.'
                              : 'Expected sentence: "${builder.expectedSentence}"',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: _builderCorrect
                                ? semantic.success
                                : semantic.warning,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(builder.explanation, style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      key: const ValueKey('sb-next-btn'),
                      onPressed: () => _resetBuilder(advance: true),
                      icon: const Icon(Icons.arrow_forward_rounded),
                      label: const Text('Next Sentence'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWritingPracticeSection(
    ThemeData theme,
    ColorScheme scheme,
    GrammoraSemanticColors semantic,
  ) {
    final prompt = _currentPrompt;
    final wordCount = _countWords(_writingController.text);
    final entries = widget.controller.writingEntries;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: List.generate(
              widget.controller.writingPrompts.length,
              (index) {
                final item = widget.controller.writingPrompts[index];
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(item.title),
                    selected: _promptIndex == index,
                    onSelected: (_) => setState(() {
                      _promptIndex = index;
                      _showSampleResponse = false;
                      _savedBanner = null;
                    }),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: scheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    prompt.contextTag,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: scheme.onSecondaryContainer,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  prompt.title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  prompt.prompt,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Writing Checklist',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                ...prompt.checklist.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      children: [
                        Icon(
                          Icons.check_circle_outline_rounded,
                          size: 16,
                          color: semantic.success,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(item, style: theme.textTheme.bodySmall),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      key: const ValueKey('write-use-starter-btn'),
                      onPressed: () {
                        setState(() {
                          _writingController.text = prompt.starterTemplate;
                          _savedBanner = null;
                        });
                      },
                      icon: const Icon(Icons.auto_fix_high_rounded, size: 17),
                      label: const Text('Use Starter Template'),
                    ),
                    TextButton.icon(
                      onPressed: () => setState(
                        () => _showSampleResponse = !_showSampleResponse,
                      ),
                      icon: const Icon(Icons.visibility_outlined, size: 17),
                      label: Text(
                        _showSampleResponse ? 'Hide Example' : 'Model Example',
                      ),
                    ),
                  ],
                ),
                if (_showSampleResponse) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: semantic.successContainer.withAlpha(115),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      prompt.sampleResponse,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                TextField(
                  key: const ValueKey('writing-response-field'),
                  controller: _writingController,
                  minLines: 4,
                  maxLines: 7,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Write your response here...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      '$wordCount ${wordCount == 1 ? 'word' : 'words'}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      prompt.focusTip,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                if (_savedBanner != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: semantic.successContainer.withAlpha(140),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      _savedBanner!,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: semantic.success,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    key: const ValueKey('writing-save-btn'),
                    onPressed: _saveWriting,
                    icon: const Icon(Icons.save_rounded),
                    label: const Text('Save Writing Practice'),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (entries.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text(
            'My Writing Entries',
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 10),
          ...entries.take(5).map(
                (entry) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  entry.title,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              Text(
                                '${entry.wordCount} words',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            entry.responseText,
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
        ],
      ],
    );
  }
}

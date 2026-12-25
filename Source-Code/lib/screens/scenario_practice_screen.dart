import 'package:flutter/material.dart';

import '../models/communication_models.dart';
import '../state/grammora_controller.dart';
import '../theme/app_theme.dart';

/// Interactive English communication practice lesson with phrase tips and tone review.
class ScenarioPracticeScreen extends StatefulWidget {
  const ScenarioPracticeScreen({
    super.key,
    required this.scenarios,
    required this.initialIndex,
    required this.controller,
  });

  final List<CommunicationScenario> scenarios;
  final int initialIndex;
  final GrammoraController controller;

  @override
  State<ScenarioPracticeScreen> createState() => _ScenarioPracticeScreenState();
}

class _ScenarioPracticeScreenState extends State<ScenarioPracticeScreen> {
  final _noteController = TextEditingController();
  late int _currentIndex;
  int? _selectedChoiceIndex;
  bool _showKeyPhrases = true;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, widget.scenarios.length - 1);
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  CommunicationScenario get _scenario => widget.scenarios[_currentIndex];

  Future<void> _selectChoice(int index) async {
    if (_selectedChoiceIndex != null) return;
    setState(() => _selectedChoiceIndex = index);
    await widget.controller.recordCommunicationDecision(
      scenario: _scenario,
      selectedChoiceIndex: index,
      userNote: _noteController.text.trim(),
    );
  }

  void _nextScenario() {
    if (_currentIndex + 1 >= widget.scenarios.length) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _currentIndex++;
      _selectedChoiceIndex = null;
      _noteController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = theme.extension<GrammoraSemanticColors>()!;
    final scenario = _scenario;
    final hasPicked = _selectedChoiceIndex != null;
    final isBestSelected = _selectedChoiceIndex == scenario.bestChoiceIndex;

    return Scaffold(
      appBar: AppBar(
        title: Text('Lesson ${_currentIndex + 1} of ${widget.scenarios.length}'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: scheme.secondaryContainer,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                scenario.context,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: scheme.onSecondaryContainer,
                                ),
                              ),
                            ),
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
                                '${scenario.registerTag} • ${scenario.estimatedMinutes} min',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: scheme.onPrimaryContainer,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          scenario.title,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          scenario.situation,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        if (scenario.partnerLine.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: scheme.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: scheme.outlineVariant),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.chat_bubble_outline_rounded,
                                  size: 18,
                                  color: scheme.primary,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    scenario.partnerLine,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (scenario.keyPhrases.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          InkWell(
                            onTap: () => setState(
                              () => _showKeyPhrases = !_showKeyPhrases,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.record_voice_over_rounded,
                                  size: 20,
                                  color: semantic.success,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Useful Phrase Frameworks',
                                    style:
                                        theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                Icon(
                                  _showKeyPhrases
                                      ? Icons.expand_less_rounded
                                      : Icons.expand_more_rounded,
                                ),
                              ],
                            ),
                          ),
                          if (_showKeyPhrases) ...[
                            const SizedBox(height: 12),
                            ...scenario.keyPhrases.map(
                              (tip) => Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: semantic.successContainer
                                        .withAlpha(110),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        tip.phrasePattern,
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        tip.whenToUse,
                                        style: theme.textTheme.bodySmall,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Example: "${tip.exampleLine}"',
                                        style:
                                            theme.textTheme.bodySmall?.copyWith(
                                          color: scheme.onSurfaceVariant,
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                Text(
                  scenario.speakerPrompt,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                if (!hasPicked) ...[
                  TextField(
                    controller: _noteController,
                    maxLines: 1,
                    decoration: InputDecoration(
                      hintText: 'Optional reflection note for your Journal...',
                      prefixIcon: const Icon(Icons.edit_note_rounded),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                ...List.generate(scenario.choices.length, (index) {
                  final choice = scenario.choices[index];
                  final isSelected = _selectedChoiceIndex == index;
                  final isBest = index == scenario.bestChoiceIndex;

                  Color bg = scheme.surfaceContainerLow;
                  Color border = scheme.outlineVariant;
                  if (hasPicked) {
                    if (isBest) {
                      bg = semantic.successContainer.withAlpha(180);
                      border = semantic.success;
                    } else if (isSelected) {
                      bg = semantic.warningContainer.withAlpha(180);
                      border = semantic.warning;
                    }
                  }

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: InkWell(
                      onTap: hasPicked ? null : () => _selectChoice(index),
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: border,
                            width: (hasPicked && (isBest || isSelected))
                                ? 1.8
                                : 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    choice.text,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                if (hasPicked && isBest)
                                  Icon(
                                    Icons.check_circle_rounded,
                                    color: semantic.success,
                                    size: 20,
                                  ),
                              ],
                            ),
                            if (hasPicked) ...[
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: isBest
                                      ? semantic.success.withAlpha(30)
                                      : scheme.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  choice.registerLabel,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: isBest
                                        ? semantic.success
                                        : scheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                choice.feedback,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Why: ${choice.whyItWorks}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                }),
                if (hasPicked) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isBestSelected
                          ? semantic.successContainer
                          : semantic.warningContainer,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      isBestSelected
                          ? 'Great communication choice! Saved to your Journal.'
                          : 'Saved to your Journal — compare the highlighted response above to refine tone.',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: isBestSelected
                            ? semantic.success
                            : semantic.warning,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      key: const ValueKey('comm-next-lesson-btn'),
                      onPressed: _nextScenario,
                      icon: const Icon(Icons.arrow_forward_rounded),
                      label: Text(
                        _currentIndex + 1 >= widget.scenarios.length
                            ? 'Finish Lesson Set'
                            : 'Next Communication Lesson',
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

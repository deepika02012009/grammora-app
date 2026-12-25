import 'package:flutter/material.dart';

import '../models/communication_models.dart';
import '../state/grammora_controller.dart';
import '../theme/app_theme.dart';
import 'vocabulary_screen.dart';

/// Directory of practical English communication & register scenarios.
class CommunicationScreen extends StatelessWidget {
  const CommunicationScreen({
    super.key,
    required this.controller,
  });

  final GrammoraController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            children: [
              Text('Communication Lab', style: theme.textTheme.headlineMedium),
              const SizedBox(height: 4),
              Text(
                'Practice tone, clarity, and polite phrasing across real conversations.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => VocabularyScreen(controller: controller),
                    ),
                  ),
                  icon: const Icon(Icons.translate_rounded, size: 18),
                  label: Text(
                    'Open Vocabulary (${controller.vocabularyWords.length} words)',
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ...controller.scenarios.map(
                (scenario) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    child: InkWell(
                      onTap: () => _openScenarioPractice(context, scenario),
                      borderRadius: BorderRadius.circular(20),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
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
                                    color: scheme.secondaryContainer,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    scenario.context,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: scheme.onSecondaryContainer,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    scenario.registerTag,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  color: scheme.onSurfaceVariant,
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              scenario.title,
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              scenario.situation,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openScenarioPractice(
    BuildContext context,
    CommunicationScenario scenario,
  ) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        int? selectedIndex;
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            final theme = Theme.of(sheetContext);
            final scheme = theme.colorScheme;
            final semantic = theme.extension<GrammoraSemanticColors>()!;

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(scenario.title, style: theme.textTheme.titleLarge),
                  const SizedBox(height: 6),
                  Text(
                    scenario.situation,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    scenario.speakerPrompt,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...List.generate(scenario.choices.length, (index) {
                    final choice = scenario.choices[index];
                    final isSelected = selectedIndex == index;
                    final isBest = index == scenario.bestChoiceIndex;
                    final hasPicked = selectedIndex != null;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: InkWell(
                        onTap: hasPicked
                            ? null
                            : () async {
                                setSheetState(() => selectedIndex = index);
                                await controller.recordCommunicationDecision(
                                  scenario: scenario,
                                  selectedChoiceIndex: index,
                                );
                              },
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: hasPicked && isBest
                                ? semantic.successContainer
                                : hasPicked && isSelected
                                    ? semantic.warningContainer
                                    : scheme.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: hasPicked && isBest
                                  ? semantic.success
                                  : scheme.outlineVariant,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                choice.text,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (hasPicked) ...[
                                const SizedBox(height: 6),
                                Text(
                                  '${choice.registerLabel}: ${choice.feedback}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: isBest
                                        ? semantic.success
                                        : scheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

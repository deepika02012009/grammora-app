import 'package:flutter/material.dart';

import '../models/grammar_models.dart';
import '../theme/app_theme.dart';

/// Interactive daily micro-challenge right on the Home screen.
class QuickChoiceCard extends StatelessWidget {
  const QuickChoiceCard({
    super.key,
    required this.question,
    required this.selectedOptionIndex,
    required this.onSelectOption,
    required this.onNextChallenge,
  });

  final GrammarQuestion question;
  final int? selectedOptionIndex;
  final ValueChanged<int> onSelectOption;
  final VoidCallback onNextChallenge;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = theme.extension<GrammoraSemanticColors>()!;
    final hasAnswered = selectedOptionIndex != null;
    final isCorrect = selectedOptionIndex == question.correctIndex;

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
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.lightbulb_outline_rounded,
                        size: 15,
                        color: scheme.onPrimaryContainer,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Quick Informed Choice',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Text(
                  question.topicTitle,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              question.prompt,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              question.sentenceWithBlank,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: List.generate(question.options.length, (index) {
                final option = question.options[index];
                final isSelected = selectedOptionIndex == index;
                final isRightAnswer = index == question.correctIndex;

                Color? bg;
                Color? border;
                Color? fg;
                if (hasAnswered) {
                  if (isRightAnswer) {
                    bg = semantic.successContainer;
                    border = semantic.success;
                    fg = semantic.success;
                  } else if (isSelected) {
                    bg = scheme.errorContainer;
                    border = scheme.error;
                    fg = scheme.onErrorContainer;
                  }
                }

                return InkWell(
                  onTap: () => onSelectOption(index),
                  borderRadius: BorderRadius.circular(14),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: bg ?? scheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: border ?? scheme.outlineVariant,
                        width: isSelected || (hasAnswered && isRightAnswer)
                            ? 1.5
                            : 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (hasAnswered && isRightAnswer) ...[
                          Icon(
                            Icons.check_circle_rounded,
                            size: 16,
                            color: semantic.success,
                          ),
                          const SizedBox(width: 6),
                        ] else if (hasAnswered && isSelected) ...[
                          Icon(
                            Icons.cancel_rounded,
                            size: 16,
                            color: scheme.error,
                          ),
                          const SizedBox(width: 6),
                        ],
                        Text(
                          option,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: fg ?? scheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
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
                          ? 'Great decision — saved to your Journal'
                          : 'Good check — saved to your Journal',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color:
                            isCorrect ? semantic.success : semantic.warning,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      question.ruleExplanation,
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Watch out: ${question.commonTrap}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: onNextChallenge,
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: const Text('Next Challenge'),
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

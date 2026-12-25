import 'package:flutter/material.dart';

import '../models/grammar_models.dart';
import '../state/grammora_controller.dart';
import '../theme/app_theme.dart';

/// Full lesson screen presenting simple grammar explanations, examples, and practice.
class LessonDetailScreen extends StatefulWidget {
  const LessonDetailScreen({
    super.key,
    required this.topic,
    required this.controller,
  });

  final GrammarTopic topic;
  final GrammoraController controller;

  @override
  State<LessonDetailScreen> createState() => _LessonDetailScreenState();
}

class _LessonDetailScreenState extends State<LessonDetailScreen> {
  int? _selectedOptionIndex;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = theme.extension<GrammoraSemanticColors>()!;
    final topic = widget.topic;
    final matchingQuestions = widget.controller.questions
        .where((q) => q.topicId == topic.id)
        .toList();
    final question = matchingQuestions.isEmpty ? null : matchingQuestions.first;

    return Scaffold(
      appBar: AppBar(
        title: Text(topic.title),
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
                            _MetaPill(
                              label: topic.level.label,
                              background: scheme.secondaryContainer,
                              foreground: scheme.onSecondaryContainer,
                            ),
                            _MetaPill(
                              label: topic.category,
                              background: scheme.primaryContainer,
                              foreground: scheme.onPrimaryContainer,
                            ),
                            _MetaPill(
                              label:
                                  '${topic.rules.length} rules • ${topic.estimatedMinutes} min',
                              background: scheme.surfaceContainerHighest,
                              foreground: scheme.onSurfaceVariant,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          topic.summary,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Simple Explanations & Examples',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                ...List.generate(topic.rules.length, (index) {
                  final rule = topic.rules[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _RuleCard(
                      stepNumber: index + 1,
                      rule: rule,
                    ),
                  );
                }),
                if (question != null) ...[
                  const SizedBox(height: 10),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.quiz_outlined,
                                size: 20,
                                color: scheme.primary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Try a Quick Check',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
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
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children:
                                List.generate(question.options.length, (idx) {
                              final isSelected = _selectedOptionIndex == idx;
                              final isCorrect = idx == question.correctIndex;
                              final hasAnswered = _selectedOptionIndex != null;

                              return ChoiceChip(
                                label: Text(question.options[idx]),
                                selected: isSelected,
                                onSelected: hasAnswered
                                    ? null
                                    : (_) async {
                                        setState(
                                          () => _selectedOptionIndex = idx,
                                        );
                                        await widget.controller
                                            .recordGrammarDecision(
                                          question: question,
                                          selectedOptionIndex: idx,
                                        );
                                      },
                                selectedColor: isCorrect
                                    ? semantic.successContainer
                                    : scheme.errorContainer,
                              );
                            }),
                          ),
                          if (_selectedOptionIndex != null) ...[
                            const SizedBox(height: 14),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: _selectedOptionIndex ==
                                        question.correctIndex
                                    ? semantic.successContainer.withAlpha(140)
                                    : semantic.warningContainer.withAlpha(150),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _selectedOptionIndex ==
                                            question.correctIndex
                                        ? 'Correct! Saved to your Journal.'
                                        : 'Good review! Preferred choice: "${question.correctChoice}"',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: _selectedOptionIndex ==
                                              question.correctIndex
                                          ? semantic.success
                                          : semantic.warning,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    question.ruleExplanation,
                                    style: theme.textTheme.bodySmall,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Common trap: ${question.commonTrap}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                      fontStyle: FontStyle.italic,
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
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: foreground,
        ),
      ),
    );
  }
}

class _RuleCard extends StatelessWidget {
  const _RuleCard({
    required this.stepNumber,
    required this.rule,
  });

  final int stepNumber;
  final GrammarRule rule;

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
                CircleAvatar(
                  radius: 14,
                  backgroundColor: scheme.primaryContainer,
                  child: Text(
                    '$stepNumber',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    rule.heading,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              rule.explanation,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: semantic.successContainer.withAlpha(135),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.check_circle_rounded,
                    size: 18,
                    color: semantic.success,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      rule.correctExample,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: scheme.errorContainer.withAlpha(140),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.cancel_rounded,
                    size: 18,
                    color: scheme.error,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      rule.incorrectExample,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onErrorContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (rule.quickTip.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: semantic.warningContainer.withAlpha(140),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.lightbulb_outline_rounded,
                      size: 17,
                      color: semantic.warning,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Tip: ${rule.quickTip}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w500,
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
    );
  }
}

import 'package:flutter/material.dart';

import '../models/grammar_models.dart';
import '../state/grammora_controller.dart';
import '../widgets/topic_card.dart';

/// Grammar topic directory with difficulty filter chips.
class GrammarHubScreen extends StatefulWidget {
  const GrammarHubScreen({
    super.key,
    required this.controller,
  });

  final GrammoraController controller;

  @override
  State<GrammarHubScreen> createState() => _GrammarHubScreenState();
}

class _GrammarHubScreenState extends State<GrammarHubScreen> {
  GrammarLevel? _selectedLevel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final topics = _selectedLevel == null
        ? widget.controller.topics
        : widget.controller.topics
            .where((t) => t.level == _selectedLevel)
            .toList();

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            children: [
              Text('Grammar Mastery', style: theme.textTheme.headlineMedium),
              const SizedBox(height: 4),
              Text(
                'Explore clear rules, contrasting examples, and informed-choice drills.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilterChip(
                    label: const Text('All Levels'),
                    selected: _selectedLevel == null,
                    onSelected: (_) => setState(() => _selectedLevel = null),
                  ),
                  ...GrammarLevel.values.map(
                    (level) => FilterChip(
                      label: Text(level.label),
                      selected: _selectedLevel == level,
                      onSelected: (_) =>
                          setState(() => _selectedLevel = level),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ...topics.map(
                (topic) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TopicCard(
                    topic: topic,
                    onTap: () => _showTopicPreview(context, topic),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showTopicPreview(BuildContext context, GrammarTopic topic) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) {
        final theme = Theme.of(context);
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(topic.title, style: theme.textTheme.titleLarge),
              const SizedBox(height: 6),
              Text(
                topic.summary,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              ...topic.rules.map(
                (rule) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        rule.heading,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(rule.explanation, style: theme.textTheme.bodySmall),
                      const SizedBox(height: 6),
                      Text(
                        '✓ ${rule.correctExample}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '✗ ${rule.incorrectExample}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

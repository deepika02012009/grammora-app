import 'package:flutter/material.dart';

import '../models/learning_record.dart';
import '../state/grammora_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/activity_bar_chart.dart';

/// Dashboard displaying the learner's grammar and communication activity metrics.
class ActivityDashboardScreen extends StatefulWidget {
  const ActivityDashboardScreen({
    super.key,
    required this.controller,
  });

  final GrammoraController controller;

  @override
  State<ActivityDashboardScreen> createState() =>
      _ActivityDashboardScreenState();
}

class _ActivityDashboardScreenState extends State<ActivityDashboardScreen> {
  ActivityPeriod _period = ActivityPeriod.sevenDays;

  String _formatTimestamp(String iso) {
    final dt = DateTime.tryParse(iso);
    if (dt == null) return '';
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '${dt.day}/${dt.month} • $hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = theme.extension<GrammoraSemanticColors>()!;
    final controller = widget.controller;

    final filtered = controller.decisionsForPeriod(_period);
    final accuracy = controller.accuracyForDecisions(filtered);
    final practicedTopics = controller.distinctTopicsPracticedCount(filtered);
    final totalAvailableTopics =
        controller.topics.length + controller.scenarios.length;
    final grammarEntries = filtered
        .where((e) => e.itemType != DecisionItemType.communication)
        .toList();
    final commEntries = filtered
        .where((e) => e.itemType == DecisionItemType.communication)
        .toList();
    final topicSummaries = controller.topicSummaries(filtered);
    final buckets = controller.lastSevenDaysActivity();
    final snapshot = controller.userProgressSnapshot;

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            children: [
              Text(
                'Learning Activity',
                style: theme.textTheme.headlineMedium,
              ),
              const SizedBox(height: 4),
              Text(
                controller.currentUser != null
                    ? 'Individual progress for ${controller.currentUser!.name}'
                    : 'Track your grammar accuracy, speaking habits, and study streak.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 14),
              _IndividualProgressCard(
                snapshot: snapshot,
                semantic: semantic,
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                children: ActivityPeriod.values
                    .map(
                      (period) => ChoiceChip(
                        label: Text(period.label),
                        selected: _period == period,
                        onSelected: (_) => setState(() => _period = period),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 16),
              GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.65,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _KpiCard(
                    icon: Icons.bolt_rounded,
                    label: 'Total Activities',
                    value: '${filtered.length}',
                    accent: scheme.primary,
                    container: scheme.primaryContainer,
                  ),
                  _KpiCard(
                    icon: Icons.verified_rounded,
                    label: 'Accuracy Rate',
                    value: filtered.isEmpty ? '—' : '$accuracy%',
                    accent: semantic.success,
                    container: semantic.successContainer,
                  ),
                  _KpiCard(
                    icon: Icons.local_fire_department_rounded,
                    label: 'Active Streak',
                    value:
                        '${controller.currentStreakDays} ${controller.currentStreakDays == 1 ? 'day' : 'days'}',
                    accent: semantic.warning,
                    container: semantic.warningContainer,
                  ),
                  _KpiCard(
                    icon: Icons.track_changes_rounded,
                    label: 'Topics Explored',
                    value: '$practicedTopics / $totalAvailableTopics',
                    accent: scheme.secondary,
                    container: scheme.secondaryContainer,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ActivityBarChart(
                buckets: buckets,
                dailyGoal: controller.dailyGoal,
              ),
              const SizedBox(height: 16),
              _ModeSplitCard(
                grammarCount: grammarEntries.length,
                grammarAccuracy:
                    controller.accuracyForDecisions(grammarEntries),
                commCount: commEntries.length,
                commAccuracy: controller.accuracyForDecisions(commEntries),
              ),
              const SizedBox(height: 16),
              if (filtered.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'No activities recorded in ${_period.label}',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Complete a grammar drill or communication scenario to populate your activity chart and topic mastery breakdown.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            FilledButton.icon(
                              onPressed: () => controller.selectTab(1),
                              icon: const Icon(Icons.menu_book_rounded),
                              label: const Text('Practice Grammar'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => controller.selectTab(2),
                              icon: const Icon(Icons.forum_rounded),
                              label: const Text('Communication Lab'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                )
              else ...[
                _TopicPerformanceCard(summaries: topicSummaries),
                const SizedBox(height: 16),
                Text(
                  'Activity Timeline',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 10),
                ...filtered.take(8).map(
                      (entry) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Card(
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            leading: CircleAvatar(
                              backgroundColor: entry.isCorrect
                                  ? semantic.successContainer
                                  : semantic.warningContainer,
                              child: Icon(
                                entry.itemType == DecisionItemType.grammar
                                    ? Icons.spellcheck_rounded
                                    : entry.itemType ==
                                            DecisionItemType.vocabulary
                                        ? Icons.translate_rounded
                                        : entry.itemType ==
                                                DecisionItemType.writing
                                            ? Icons.edit_note_rounded
                                            : Icons.forum_rounded,
                                color: entry.isCorrect
                                    ? semantic.success
                                    : semantic.warning,
                                size: 20,
                              ),
                            ),
                            title: Text(
                              entry.topicTitle,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 2),
                                Text(
                                  'Choice: "${entry.selectedChoice}"',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${entry.itemType.label} • ${entry.isCorrect ? 'Accurate' : 'Reviewed'} • ${_formatTimestamp(entry.timestampIso)}',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                            trailing: IconButton(
                              onPressed: () =>
                                  controller.toggleBookmark(entry.id),
                              icon: Icon(
                                entry.bookmarked
                                    ? Icons.bookmark_rounded
                                    : Icons.bookmark_border_rounded,
                                color: entry.bookmarked
                                    ? scheme.primary
                                    : scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
    required this.container,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color accent;
  final Color container;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: container,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: accent),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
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

class _ModeSplitCard extends StatelessWidget {
  const _ModeSplitCard({
    required this.grammarCount,
    required this.grammarAccuracy,
    required this.commCount,
    required this.commAccuracy,
  });

  final int grammarCount;
  final int grammarAccuracy;
  final int commCount;
  final int commAccuracy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = theme.extension<GrammoraSemanticColors>()!;
    final total = grammarCount + commCount;
    final grammarRatio = total == 0 ? 0.5 : grammarCount / total;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Practice Balance',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                height: 10,
                child: Row(
                  children: [
                    Expanded(
                      flex: (grammarRatio * 100).round().clamp(1, 99),
                      child: Container(
                        color: total == 0
                            ? scheme.surfaceContainerHighest
                            : scheme.primary,
                      ),
                    ),
                    Expanded(
                      flex: ((1 - grammarRatio) * 100).round().clamp(1, 99),
                      child: Container(
                        color: total == 0
                            ? scheme.surfaceContainerHigh
                            : semantic.success,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Grammar: $grammarCount ${grammarCount == 1 ? 'activity' : 'activities'}'
                    '${grammarCount == 0 ? '' : ' ($grammarAccuracy%)'}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    'Speak: $commCount ${commCount == 1 ? 'activity' : 'activities'}'
                    '${commCount == 0 ? '' : ' ($commAccuracy%)'}',
                    textAlign: TextAlign.end,
                    style: theme.textTheme.bodySmall?.copyWith(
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

class _TopicPerformanceCard extends StatelessWidget {
  const _TopicPerformanceCard({required this.summaries});

  final List<TopicActivitySummary> summaries;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Topic Breakdown',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            ...summaries.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.topicTitle,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Text(
                          '${item.correctCount}/${item.attempts} (${item.accuracyPercent}%)',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: item.accuracyPercent / 100,
                        minHeight: 7,
                        backgroundColor: scheme.surfaceContainerHighest,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IndividualProgressCard extends StatelessWidget {
  const _IndividualProgressCard({
    required this.snapshot,
    required this.semantic,
  });

  final UserProgressSnapshot snapshot;
  final GrammoraSemanticColors semantic;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${snapshot.learnerName}\'s Progress',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${snapshot.masteryTier} • ${snapshot.quizzesCompleted} quizzes • Best ${snapshot.bestQuizPercent}%',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: semantic.successContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${snapshot.overallPercent}% Overall',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: semantic.success,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _PillarProgressRow(
              label: 'Grammar Lessons',
              completed: snapshot.grammarTopicsCompleted,
              total: snapshot.grammarTopicsTotal,
              color: scheme.primary,
            ),
            const SizedBox(height: 8),
            _PillarProgressRow(
              label: 'Communication Scenarios',
              completed: snapshot.communicationCompleted,
              total: snapshot.communicationTotal,
              color: semantic.success,
            ),
            const SizedBox(height: 8),
            _PillarProgressRow(
              label: 'Vocabulary Saved',
              completed: snapshot.vocabularySaved,
              total: snapshot.vocabularyTotal,
              color: semantic.warning,
            ),
            const SizedBox(height: 8),
            _PillarProgressRow(
              label: 'Writing Prompts',
              completed: snapshot.writingCompleted,
              total: snapshot.writingTotal,
              color: scheme.secondary,
            ),
          ],
        ),
      ),
    );
  }
}

class _PillarProgressRow extends StatelessWidget {
  const _PillarProgressRow({
    required this.label,
    required this.completed,
    required this.total,
    required this.color,
  });

  final String label;
  final int completed;
  final int total;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final ratio = total == 0 ? 0.0 : (completed / total).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              '$completed / $total',
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 6,
            color: color,
            backgroundColor: scheme.surfaceContainerHighest,
          ),
        ),
      ],
    );
  }
}

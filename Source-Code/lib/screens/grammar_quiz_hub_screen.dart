import 'package:flutter/material.dart';

import '../models/grammar_models.dart';
import '../state/grammora_controller.dart';
import '../theme/app_theme.dart';
import 'grammar_quiz_screen.dart';

/// Hub for launching quick, standard, timed, and topic-specific multiple-choice quizzes.
class GrammarQuizHubScreen extends StatefulWidget {
  const GrammarQuizHubScreen({
    super.key,
    required this.controller,
  });

  final GrammoraController controller;

  @override
  State<GrammarQuizHubScreen> createState() => _GrammarQuizHubScreenState();
}

class _GrammarQuizHubScreenState extends State<GrammarQuizHubScreen> {
  GrammarLevel? _levelFilter;
  bool _timedMode = false;

  void _launchQuiz({
    required String title,
    required List<GrammarQuestion> questions,
  }) {
    if (questions.isEmpty) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GrammarQuizScreen(
          title: title,
          questions: questions,
          controller: widget.controller,
          secondsPerQuestion: _timedMode ? 25 : null,
        ),
      ),
    );
  }

  List<GrammarTopic> _filteredTopics() {
    if (_levelFilter == null) return widget.controller.topics;
    return widget.controller.topics
        .where((t) => t.level == _levelFilter)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = theme.extension<GrammoraSemanticColors>()!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Multiple-Choice Quizzes'),
      ),
      body: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          final topics = _filteredTopics();
          final allowedTopicIds = topics.map((t) => t.id).toSet();
          final matchingQuestions = widget.controller.questions
              .where((q) => allowedTopicIds.contains(q.topicId))
              .toList();
          final results = widget.controller.quizResults;

          return SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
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
                          const Text(
                            'MCQ Grammar Arena',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '4-option multiple-choice questions with instant explanations, common-trap alerts, and score history.',
                            style: TextStyle(
                              color: Colors.white.withAlpha(225),
                              fontSize: 13,
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              _SummaryBadge(
                                label: 'Quizzes Done',
                                value: '${results.length}',
                              ),
                              const SizedBox(width: 10),
                              _SummaryBadge(
                                label: 'Best Score',
                                value: results.isEmpty
                                    ? '—'
                                    : '${widget.controller.bestOverallQuizScore}%',
                              ),
                              const SizedBox(width: 10),
                              _SummaryBadge(
                                label: 'MCQ Bank',
                                value: '${widget.controller.questions.length}',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Card(
                      child: SwitchListTile(
                        title: const Text(
                          'Timed Challenge Mode',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: const Text(
                          'Adds a 25-second-per-question countdown timer',
                        ),
                        secondary: Icon(
                          Icons.timer_outlined,
                          color: scheme.primary,
                        ),
                        value: _timedMode,
                        onChanged: (value) =>
                            setState(() => _timedMode = value),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Choose a Quiz Length',
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 10),
                    _QuizPresetTile(
                      key: const ValueKey('preset-quick-5'),
                      icon: Icons.flash_on_rounded,
                      title: 'Quick 5-Question Quiz',
                      subtitle: 'Fast 5-MCQ warm-up across core grammar rules',
                      badge: '5 MCQs',
                      accent: scheme.primary,
                      container: scheme.primaryContainer,
                      onTap: () => _launchQuiz(
                        title: 'Quick 5-Question Quiz',
                        questions: matchingQuestions.take(5).toList(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    _QuizPresetTile(
                      key: const ValueKey('preset-standard-10'),
                      icon: Icons.assignment_turned_in_rounded,
                      title: 'Standard 10-Question Quiz',
                      subtitle: 'Balanced test covering multiple grammar rules',
                      badge: '${matchingQuestions.length >= 10 ? 10 : matchingQuestions.length} MCQs',
                      accent: semantic.success,
                      container: semantic.successContainer,
                      onTap: () => _launchQuiz(
                        title: 'Standard 10-Question Quiz',
                        questions: matchingQuestions.take(10).toList(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    _QuizPresetTile(
                      key: const ValueKey('preset-mastery-all'),
                      icon: Icons.workspace_premium_rounded,
                      title: 'Full Grammar Mastery Quiz',
                      subtitle: 'Complete assessment across filtered topics',
                      badge: '${matchingQuestions.length} MCQs',
                      accent: semantic.warning,
                      container: semantic.warningContainer,
                      onTap: () => _launchQuiz(
                        title: 'Full Grammar Mastery Quiz',
                        questions: matchingQuestions,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Topic-Specific Quizzes',
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FilterChip(
                          label: const Text('All Levels'),
                          selected: _levelFilter == null,
                          onSelected: (_) =>
                              setState(() => _levelFilter = null),
                        ),
                        ...GrammarLevel.values.map(
                          (level) => FilterChip(
                            label: Text(level.label),
                            selected: _levelFilter == level,
                            onSelected: (_) =>
                                setState(() => _levelFilter = level),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ...topics.map((topic) {
                      final topicQuestions = widget.controller.questions
                          .where((q) => q.topicId == topic.id)
                          .toList();
                      final bestScore =
                          widget.controller.bestQuizAccuracyFor(topic.title);

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Card(
                          child: ListTile(
                            onTap: () => _launchQuiz(
                              title: topic.title,
                              questions: topicQuestions,
                            ),
                            leading: CircleAvatar(
                              backgroundColor: scheme.secondaryContainer,
                              child: Icon(
                                Icons.quiz_rounded,
                                color: scheme.onSecondaryContainer,
                                size: 20,
                              ),
                            ),
                            title: Text(
                              topic.title,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            subtitle: Text(
                              '${topic.level.label} • ${topicQuestions.length} MCQs'
                              '${bestScore == null ? '' : ' • Best: $bestScore%'}',
                            ),
                            trailing: const Icon(Icons.play_arrow_rounded),
                          ),
                        ),
                      );
                    }),
                    if (results.isNotEmpty) ...[
                      const SizedBox(height: 18),
                      Text(
                        'Recent Quiz Scores',
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: 10),
                      ...results.take(5).map(
                            (result) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Card(
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor:
                                        result.accuracyPercent >= 70
                                            ? semantic.successContainer
                                            : semantic.warningContainer,
                                    child: Text(
                                      '${result.accuracyPercent}%',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: result.accuracyPercent >= 70
                                            ? semantic.success
                                            : semantic.warning,
                                      ),
                                    ),
                                  ),
                                  title: Text(
                                    result.quizTitle,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  subtitle: Text(
                                    '${result.correctCount}/${result.totalCount} correct'
                                    '${result.timed ? ' • Timed (${result.durationSeconds}s)' : ''}',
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
        },
      ),
    );
  }
}

class _SummaryBadge extends StatelessWidget {
  const _SummaryBadge({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withAlpha(35),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                color: Colors.white.withAlpha(215),
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuizPresetTile extends StatelessWidget {
  const _QuizPresetTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.accent,
    required this.container,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String badge;
  final Color accent;
  final Color container;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: container,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: accent),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: container,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  badge,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

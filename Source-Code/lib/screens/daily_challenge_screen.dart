import 'package:flutter/material.dart';

import '../models/grammar_models.dart';
import '../state/grammora_controller.dart';
import '../theme/app_theme.dart';
import 'grammar_quiz_screen.dart';

/// Daily 5-question grammar challenge screen with streak tracking and instant feedback.
class DailyChallengeScreen extends StatefulWidget {
  const DailyChallengeScreen({
    super.key,
    required this.controller,
  });

  final GrammoraController controller;

  @override
  State<DailyChallengeScreen> createState() => _DailyChallengeScreenState();
}

class _DailyChallengeScreenState extends State<DailyChallengeScreen> {
  final Map<String, int> _sessionSelections = {};

  Future<void> _pickOption(GrammarQuestion question, int optionIndex) async {
    if (_sessionSelections.containsKey(question.id) ||
        widget.controller.isDailyQuestionCompleted(question.id)) {
      return;
    }
    setState(() => _sessionSelections[question.id] = optionIndex);
    await widget.controller.recordDailyChallengeAnswer(
      question: question,
      selectedOptionIndex: optionIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = theme.extension<GrammoraSemanticColors>()!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Grammar Challenge'),
      ),
      body: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          final questions = widget.controller.dailyChallengeQuestions;
          final completedCount = widget.controller.dailyChallengeCompletedCount;
          final correctCount = widget.controller.dailyChallengeCorrectCount;
          final isComplete = widget.controller.isDailyChallengeComplete;
          final progress = questions.isEmpty
              ? 0.0
              : (completedCount / questions.length).clamp(0.0, 1.0);
          final weekBuckets = widget.controller.lastSevenDaysActivity();
          final dailyTip = widget.controller.dailyGrammarTip;

          return SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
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
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withAlpha(42),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  'DAILY SPRINT • ${widget.controller.todayDateKey}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.4,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              Icon(
                                isComplete
                                    ? Icons.emoji_events_rounded
                                    : Icons.local_fire_department_rounded,
                                color: Colors.white,
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            isComplete
                                ? 'Daily Challenge Complete!'
                                : '5-Question Grammar Challenge',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            isComplete
                                ? 'You finished all ${questions.length} challenges today with $correctCount/${questions.length} accurate.'
                                : '$completedCount of ${questions.length} completed today • Build your ${widget.controller.currentStreakDays}-day streak.',
                            style: TextStyle(
                              color: Colors.white.withAlpha(228),
                              fontSize: 13,
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 14),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 8,
                              backgroundColor: Colors.white.withAlpha(55),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Weekly Habit Strip',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: weekBuckets.map((bucket) {
                                final active = bucket.totalCount > 0;
                                return Expanded(
                                  child: Column(
                                    children: [
                                      CircleAvatar(
                                        radius: 15,
                                        backgroundColor: active
                                            ? semantic.successContainer
                                            : scheme.surfaceContainerHighest,
                                        child: Icon(
                                          active
                                              ? Icons.check_rounded
                                              : Icons.circle_outlined,
                                          size: 16,
                                          color: active
                                              ? semantic.success
                                              : scheme.onSurfaceVariant,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        bucket.isToday ? 'Today' : bucket.label,
                                        style:
                                            theme.textTheme.labelSmall?.copyWith(
                                          fontWeight: bucket.isToday
                                              ? FontWeight.w800
                                              : FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Text(
                                  'Daily Goal:',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                ...[3, 5, 10].map(
                                  (goal) => Padding(
                                    padding: const EdgeInsets.only(right: 6),
                                    child: ChoiceChip(
                                      key: ValueKey('daily-goal-$goal'),
                                      label: Text('$goal/day'),
                                      selected:
                                          widget.controller.dailyGoal == goal,
                                      onSelected: (_) => widget.controller
                                          .updateDailyGoal(goal),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.lightbulb_outline_rounded,
                                  size: 18,
                                  color: semantic.warning,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Today\'s Grammar Tip',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              dailyTip.heading,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              dailyTip.explanation,
                              style: theme.textTheme.bodySmall,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '✓ ${dailyTip.correctExample}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: semantic.success,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (isComplete) ...[
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.tonalIcon(
                          key: const ValueKey('daily-bonus-sprint-btn'),
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => GrammarQuizScreen(
                                title: 'Bonus Daily Sprint',
                                questions:
                                    widget.controller.bonusChallengeQuestions,
                                controller: widget.controller,
                              ),
                            ),
                          ),
                          icon: const Icon(Icons.bolt_rounded),
                          label: const Text('Play Bonus 5-Question Sprint'),
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    ...List.generate(questions.length, (index) {
                      final question = questions[index];
                      final pickedIndex = _sessionSelections[question.id];
                      final alreadySaved =
                          widget.controller.isDailyQuestionCompleted(
                        question.id,
                      );

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: _DailyChallengeCard(
                          stepNumber: index + 1,
                          question: question,
                          selectedOptionIndex: pickedIndex,
                          alreadySavedInHistory:
                              alreadySaved && pickedIndex == null,
                          onSelectOption: (optIdx) =>
                              _pickOption(question, optIdx),
                        ),
                      );
                    }),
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

class _DailyChallengeCard extends StatelessWidget {
  const _DailyChallengeCard({
    required this.stepNumber,
    required this.question,
    required this.selectedOptionIndex,
    required this.alreadySavedInHistory,
    required this.onSelectOption,
  });

  final int stepNumber;
  final GrammarQuestion question;
  final int? selectedOptionIndex;
  final bool alreadySavedInHistory;
  final ValueChanged<int> onSelectOption;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = theme.extension<GrammoraSemanticColors>()!;
    final isLocked = selectedOptionIndex != null || alreadySavedInHistory;
    final isCorrect = selectedOptionIndex == question.correctIndex;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 13,
                  backgroundColor: isLocked
                      ? semantic.successContainer
                      : scheme.primaryContainer,
                  child: isLocked
                      ? Icon(
                          Icons.check_rounded,
                          size: 16,
                          color: semantic.success,
                        )
                      : Text(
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
                    question.topicTitle,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (alreadySavedInHistory)
                  Text(
                    'Completed today',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: semantic.success,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              question.sentenceWithBlank,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(question.options.length, (idx) {
                final isSelected = selectedOptionIndex == idx;
                final isRight = idx == question.correctIndex;
                return ChoiceChip(
                  key: ValueKey('dc-${question.id}-opt-$idx'),
                  label: Text(question.options[idx]),
                  selected: isSelected || (alreadySavedInHistory && isRight),
                  onSelected: isLocked ? null : (_) => onSelectOption(idx),
                  selectedColor: isRight
                      ? semantic.successContainer
                      : scheme.errorContainer,
                );
              }),
            ),
            if (isLocked) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: (isCorrect || alreadySavedInHistory)
                      ? semantic.successContainer.withAlpha(135)
                      : semantic.warningContainer.withAlpha(150),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      alreadySavedInHistory
                          ? 'Preferred answer: "${question.correctChoice}"'
                          : isCorrect
                              ? 'Great choice! Saved to your Journal.'
                              : 'Review: Preferred answer is "${question.correctChoice}"',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                        color: (isCorrect || alreadySavedInHistory)
                            ? semantic.success
                            : semantic.warning,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      question.ruleExplanation,
                      style: theme.textTheme.bodySmall,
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

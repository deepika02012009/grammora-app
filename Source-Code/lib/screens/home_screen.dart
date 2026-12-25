import 'package:flutter/material.dart';

import '../models/learning_record.dart';
import '../state/grammora_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/daily_goal_ring.dart';
import '../widgets/logout_dialog.dart';
import '../widgets/quick_choice_card.dart';
import '../widgets/stat_pill.dart';
import 'daily_challenge_screen.dart';
import 'grammar_quiz_hub_screen.dart';
import 'vocabulary_screen.dart';
import 'writing_lab_screen.dart';

/// Attractive, user-friendly Home dashboard for Grammora.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.controller,
  });

  final GrammoraController controller;

  String _greetingText() {
    final hour = DateTime.now().hour;
    final prefix = hour < 12
        ? 'Good morning'
        : hour < 17
            ? 'Good afternoon'
            : 'Good evening';
    final user = controller.currentUser;
    return user == null ? prefix : '$prefix, ${user.firstName}';
  }

  void _showAccountSheet(BuildContext context) {
    final user = controller.currentUser;
    if (user == null) {
      controller.openRegistrationFromGuest();
      return;
    }

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        final scheme = theme.colorScheme;
        final semantic = theme.extension<GrammoraSemanticColors>()!;
        final snapshot = controller.userProgressSnapshot;
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: scheme.primaryContainer,
                    child: Text(
                      user.initials,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user.name, style: theme.textTheme.titleMedium),
                        Text(
                          user.email,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: scheme.outlineVariant),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${snapshot.masteryTier} • ${snapshot.overallPercent}% Overall Progress',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Grammar ${snapshot.grammarTopicsCompleted}/${snapshot.grammarTopicsTotal} • Speak ${snapshot.communicationCompleted}/${snapshot.communicationTotal} • Vocab ${snapshot.vocabularySaved}/${snapshot.vocabularyTotal} • Writing ${snapshot.writingCompleted}/${snapshot.writingTotal}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: semantic.successContainer.withAlpha(140),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.verified_user_rounded,
                      size: 18,
                      color: semantic.success,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Active session • Salted PBKDF2-SHA256',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: semantic.success,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                key: const ValueKey('account-logout-btn'),
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  showLogoutConfirmationDialog(
                    context: context,
                    controller: controller,
                  );
                },
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Log Out'),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = theme.extension<GrammoraSemanticColors>()!;
    final isDark = theme.brightness == Brightness.dark;
    final recommended = controller.recommendedTopic;
    final recentDecisions = controller.decisions.take(3).toList();
    final masteryMap = controller.skillMasteryByCategory;

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            children: [
              _HeaderBar(
                greeting: _greetingText(),
                userInitials: controller.currentUser?.initials,
                isDark: isDark,
                onToggleTheme: controller.toggleThemeMode,
                onAccountTap: () => _showAccountSheet(context),
              ),
              const SizedBox(height: 18),
              _HeroLearningCard(
                recommendedTitle: recommended.title,
                recommendedCategory: recommended.category,
                estimatedMinutes: recommended.estimatedMinutes,
                completedToday: controller.decisionsTodayCount,
                dailyGoal: controller.dailyGoal,
                dailyProgress: controller.dailyGoalProgress,
                streakDays: controller.currentStreakDays,
                accuracyPercent: controller.accuracyPercent,
                totalDecisions: controller.decisions.length,
                semantic: semantic,
                onStartPractice: () => controller.selectTab(1),
              ),
              const SizedBox(height: 16),
              _DailyChallengeBanner(
                completedCount: controller.dailyChallengeCompletedCount,
                totalCount: controller.dailyChallengeQuestions.length,
                correctCount: controller.dailyChallengeCorrectCount,
                isComplete: controller.isDailyChallengeComplete,
                semantic: semantic,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        DailyChallengeScreen(controller: controller),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Text(
                'Choose Your Focus',
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _FocusTrackCard(
                      icon: Icons.auto_stories_rounded,
                      title: 'Grammar Mastery',
                      subtitle:
                          '${controller.topics.length} core tracks • Rules & traps',
                      accentColor: scheme.primary,
                      containerColor: scheme.primaryContainer,
                      onAccentColor: scheme.onPrimaryContainer,
                      onTap: () => controller.selectTab(1),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _FocusTrackCard(
                      icon: Icons.forum_rounded,
                      title: 'Communication Lab',
                      subtitle:
                          '${controller.scenarios.length} scenarios • Tone & clarity',
                      accentColor: semantic.success,
                      containerColor: semantic.successContainer,
                      onAccentColor: semantic.success,
                      onTap: () => controller.selectTab(2),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Card(
                child: InkWell(
                  key: const ValueKey('home-vocabulary-card'),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          VocabularyScreen(controller: controller),
                    ),
                  ),
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: semantic.warningContainer,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            Icons.translate_rounded,
                            color: semantic.warning,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Vocabulary Builder',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Word spotlight: "${controller.featuredVocabularyWord.word}" • ${controller.vocabularyWords.length} words with meanings & examples',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: scheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: InkWell(
                  key: const ValueKey('home-quizzes-card'),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          GrammarQuizHubScreen(controller: controller),
                    ),
                  ),
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: scheme.primaryContainer,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            Icons.quiz_rounded,
                            color: scheme.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Multiple-Choice Quizzes',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${controller.questions.length} 4-option MCQs • Quick, standard & timed modes',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: scheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: InkWell(
                  key: const ValueKey('home-writing-card'),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => WritingLabScreen(controller: controller),
                    ),
                  ),
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: semantic.successContainer,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            Icons.edit_note_rounded,
                            color: semantic.success,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Sentence & Writing Lab',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${controller.sentenceBuilders.length} sentence builders • ${controller.writingPrompts.length} guided writing prompts',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: scheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              QuickChoiceCard(
                question: controller.dailyQuickQuestion,
                selectedOptionIndex: controller.quickSelectedOptionIndex,
                onSelectOption: controller.answerQuickQuestion,
                onNextChallenge: controller.nextQuickQuestion,
              ),
              const SizedBox(height: 22),
              _SkillMasterySection(
                masteryMap: masteryMap,
                onViewActivity: () => controller.selectTab(3),
              ),
              const SizedBox(height: 22),
              _RecentDecisionsSection(
                decisions: recentDecisions,
                onViewAll: () => controller.selectTab(4),
                onToggleBookmark: controller.toggleBookmark,
                onStartFirstPractice: () => controller.selectTab(1),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderBar extends StatelessWidget {
  const _HeaderBar({
    required this.greeting,
    required this.userInitials,
    required this.isDark,
    required this.onToggleTheme,
    required this.onAccountTap,
  });

  final String greeting;
  final String? userInitials;
  final bool isDark;
  final VoidCallback onToggleTheme;
  final VoidCallback onAccountTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: scheme.primaryContainer,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(
            Icons.spellcheck_rounded,
            color: scheme.onPrimaryContainer,
            size: 24,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Grammora',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                '$greeting — sharpen grammar & clarity',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        IconButton.filledTonal(
          onPressed: onToggleTheme,
          tooltip: isDark ? 'Switch to light mode' : 'Switch to dark mode',
          icon: Icon(
            isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
          ),
        ),
        const SizedBox(width: 8),
        InkWell(
          onTap: onAccountTap,
          borderRadius: BorderRadius.circular(20),
          child: CircleAvatar(
            radius: 20,
            backgroundColor: scheme.secondaryContainer,
            child: userInitials != null
                ? Text(
                    userInitials!,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: scheme.onSecondaryContainer,
                    ),
                  )
                : Icon(
                    Icons.person_add_alt_1_rounded,
                    size: 20,
                    color: scheme.onSecondaryContainer,
                  ),
          ),
        ),
      ],
    );
  }
}

class _HeroLearningCard extends StatelessWidget {
  const _HeroLearningCard({
    required this.recommendedTitle,
    required this.recommendedCategory,
    required this.estimatedMinutes,
    required this.completedToday,
    required this.dailyGoal,
    required this.dailyProgress,
    required this.streakDays,
    required this.accuracyPercent,
    required this.totalDecisions,
    required this.semantic,
    required this.onStartPractice,
  });

  final String recommendedTitle;
  final String recommendedCategory;
  final int estimatedMinutes;
  final int completedToday;
  final int dailyGoal;
  final double dailyProgress;
  final int streakDays;
  final int accuracyPercent;
  final int totalDecisions;
  final GrammoraSemanticColors semantic;
  final VoidCallback onStartPractice;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [semantic.heroStart, semantic.heroEnd],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: semantic.heroStart.withAlpha(55),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(40),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'UP NEXT • $recommendedCategory',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      recommendedTitle,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '$estimatedMinutes-minute guided rule review & informed choices.',
                      style: TextStyle(
                        color: Colors.white.withAlpha(220),
                        fontSize: 13,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              DailyGoalRing(
                completed: completedToday,
                goal: dailyGoal,
                progress: dailyProgress,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: StatPill(
                  icon: Icons.local_fire_department_rounded,
                  label: 'Streak',
                  value: '$streakDays ${streakDays == 1 ? 'day' : 'days'}',
                  foregroundColor: Colors.white,
                  backgroundColor: Colors.white.withAlpha(35),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: StatPill(
                  icon: Icons.verified_rounded,
                  label: 'Accuracy',
                  value: totalDecisions == 0 ? '—' : '$accuracyPercent%',
                  foregroundColor: Colors.white,
                  backgroundColor: Colors.white.withAlpha(35),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: StatPill(
                  icon: Icons.history_edu_rounded,
                  label: 'Logged',
                  value: '$totalDecisions',
                  foregroundColor: Colors.white,
                  backgroundColor: Colors.white.withAlpha(35),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onStartPractice,
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: semantic.heroStart,
              ),
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Continue Practice'),
            ),
          ),
        ],
      ),
    );
  }
}

class _FocusTrackCard extends StatelessWidget {
  const _FocusTrackCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accentColor,
    required this.containerColor,
    required this.onAccentColor,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color accentColor;
  final Color containerColor;
  final Color onAccentColor;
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: containerColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: onAccentColor, size: 22),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.arrow_outward_rounded,
                    size: 18,
                    color: accentColor,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SkillMasterySection extends StatelessWidget {
  const _SkillMasterySection({
    required this.masteryMap,
    required this.onViewActivity,
  });

  final Map<String, double> masteryMap;
  final VoidCallback onViewActivity;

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
                  child: Text(
                    'Skill Progress',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: onViewActivity,
                  icon: const Icon(Icons.insights_rounded, size: 17),
                  label: const Text('Activity'),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Mastery grows as you make informed selections.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 14),
            ...masteryMap.entries.take(6).map((entry) {
              final percent = (entry.value * 100).round();
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            entry.key,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          percent == 0 ? 'Not started' : '$percent%',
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
                        value: entry.value,
                        minHeight: 7,
                        backgroundColor: scheme.surfaceContainerHighest,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _RecentDecisionsSection extends StatelessWidget {
  const _RecentDecisionsSection({
    required this.decisions,
    required this.onViewAll,
    required this.onToggleBookmark,
    required this.onStartFirstPractice,
  });

  final List<LearningDecision> decisions;
  final VoidCallback onViewAll;
  final ValueChanged<String> onToggleBookmark;
  final VoidCallback onStartFirstPractice;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = theme.extension<GrammoraSemanticColors>()!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Recent Learning Decisions',
                style: theme.textTheme.titleLarge,
              ),
            ),
            TextButton(
              onPressed: onViewAll,
              child: const Text('View Journal'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (decisions.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: scheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      Icons.bookmark_added_outlined,
                      color: scheme.onSecondaryContainer,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Your learning log starts here',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Try the Quick Informed Choice above or open a lesson to save your choices and explanations.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: onStartFirstPractice,
                    child: const Text('Explore'),
                  ),
                ],
              ),
            ),
          )
        else
          ...decisions.map(
            (decision) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        decision.isCorrect
                            ? Icons.check_circle_rounded
                            : Icons.info_rounded,
                        color: decision.isCorrect
                            ? semantic.success
                            : semantic.warning,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${decision.topicTitle} • ${decision.itemType.label}',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Selected: "${decision.selectedChoice}"',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              decision.explanation,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => onToggleBookmark(decision.id),
                        icon: Icon(
                          decision.bookmarked
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          color: decision.bookmarked
                              ? scheme.primary
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _DailyChallengeBanner extends StatelessWidget {
  const _DailyChallengeBanner({
    required this.completedCount,
    required this.totalCount,
    required this.correctCount,
    required this.isComplete,
    required this.semantic,
    required this.onTap,
  });

  final int completedCount;
  final int totalCount;
  final int correctCount;
  final bool isComplete;
  final GrammoraSemanticColors semantic;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final progress =
        totalCount == 0 ? 0.0 : (completedCount / totalCount).clamp(0.0, 1.0);

    return Card(
      child: InkWell(
        key: const ValueKey('home-daily-challenge-card'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: isComplete
                          ? semantic.successContainer
                          : semantic.warningContainer,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(
                      isComplete
                          ? Icons.emoji_events_rounded
                          : Icons.bolt_rounded,
                      color:
                          isComplete ? semantic.success : semantic.warning,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Daily Grammar Challenge',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          isComplete
                              ? 'Completed today • $correctCount/$totalCount accurate'
                              : '$completedCount/$totalCount completed today • Fresh 5-topic sprint',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: scheme.onSurfaceVariant,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 7,
                  backgroundColor: scheme.surfaceContainerHighest,
                  color: isComplete ? semantic.success : scheme.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

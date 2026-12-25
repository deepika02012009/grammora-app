import 'package:flutter/material.dart';

import '../state/grammora_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/logout_dialog.dart';

enum _JournalFilter { all, mistakes, bookmarked }

/// Persistent record of the learner's grammar and communication decisions.
class LearningJournalScreen extends StatefulWidget {
  const LearningJournalScreen({
    super.key,
    required this.controller,
  });

  final GrammoraController controller;

  @override
  State<LearningJournalScreen> createState() => _LearningJournalScreenState();
}

class _LearningJournalScreenState extends State<LearningJournalScreen> {
  _JournalFilter _filter = _JournalFilter.all;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = theme.extension<GrammoraSemanticColors>()!;
    final decisions = widget.controller.decisions.where((entry) {
      switch (_filter) {
        case _JournalFilter.all:
          return true;
        case _JournalFilter.mistakes:
          return !entry.isCorrect;
        case _JournalFilter.bookmarked:
          return entry.bookmarked;
      }
    }).toList();

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Learning Journal',
                      style: theme.textTheme.headlineMedium,
                    ),
                  ),
                  if (widget.controller.isSignedIn)
                    IconButton.filledTonal(
                      onPressed: () => showLogoutConfirmationDialog(
                        context: context,
                        controller: widget.controller,
                      ),
                      tooltip: 'Log out',
                      icon: const Icon(Icons.logout_rounded),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Every selection and rule explanation retained offline for review.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                children: [
                  FilterChip(
                    label: const Text('All'),
                    selected: _filter == _JournalFilter.all,
                    onSelected: (_) =>
                        setState(() => _filter = _JournalFilter.all),
                  ),
                  FilterChip(
                    label: const Text('Mistakes'),
                    selected: _filter == _JournalFilter.mistakes,
                    onSelected: (_) =>
                        setState(() => _filter = _JournalFilter.mistakes),
                  ),
                  FilterChip(
                    label: const Text('Bookmarked'),
                    selected: _filter == _JournalFilter.bookmarked,
                    onSelected: (_) =>
                        setState(() => _filter = _JournalFilter.bookmarked),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (decisions.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      'No matching learning decisions yet. Practice on Home or Grammar to build your log.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                )
              else
                ...decisions.map(
                  (entry) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  entry.isCorrect
                                      ? Icons.check_circle_rounded
                                      : Icons.info_rounded,
                                  size: 18,
                                  color: entry.isCorrect
                                      ? semantic.success
                                      : semantic.warning,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    '${entry.topicTitle} • ${entry.itemType.label}',
                                    style: theme.textTheme.labelMedium,
                                  ),
                                ),
                                IconButton(
                                  onPressed: () => widget.controller
                                      .toggleBookmark(entry.id),
                                  icon: Icon(
                                    entry.bookmarked
                                        ? Icons.bookmark_rounded
                                        : Icons.bookmark_border_rounded,
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              entry.promptSummary,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Your choice: ${entry.selectedChoice}',
                              style: theme.textTheme.bodySmall,
                            ),
                            if (!entry.isCorrect)
                              Text(
                                'Preferred choice: ${entry.correctChoice}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: semantic.success,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            const SizedBox(height: 6),
                            Text(
                              entry.explanation,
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
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../models/communication_models.dart';
import '../state/grammora_controller.dart';
import '../theme/app_theme.dart';
import 'scenario_practice_screen.dart';
import 'vocabulary_screen.dart';
import 'writing_lab_screen.dart';

/// Directory of practical English communication lessons, phrase guides, and scenarios.
class CommunicationScreen extends StatefulWidget {
  const CommunicationScreen({
    super.key,
    required this.controller,
  });

  final GrammoraController controller;

  @override
  State<CommunicationScreen> createState() => _CommunicationScreenState();
}

class _CommunicationScreenState extends State<CommunicationScreen> {
  final _searchController = TextEditingController();
  String? _selectedContext;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<String> _contexts() {
    final seen = <String>{};
    for (final s in widget.controller.scenarios) {
      seen.add(s.context);
    }
    return seen.toList();
  }

  List<CommunicationScenario> _filteredScenarios() {
    final normalized = _query.trim().toLowerCase();
    return widget.controller.scenarios.where((scenario) {
      if (_selectedContext != null && scenario.context != _selectedContext) {
        return false;
      }
      if (normalized.isEmpty) return true;
      return scenario.title.toLowerCase().contains(normalized) ||
          scenario.context.toLowerCase().contains(normalized) ||
          scenario.situation.toLowerCase().contains(normalized) ||
          scenario.registerTag.toLowerCase().contains(normalized);
    }).toList();
  }

  void _openLesson(
    BuildContext context,
    List<CommunicationScenario> scenarios,
    int initialIndex,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ScenarioPracticeScreen(
          scenarios: scenarios,
          initialIndex: initialIndex,
          controller: widget.controller,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = theme.extension<GrammoraSemanticColors>()!;
    final contexts = _contexts();
    final scenarios = _filteredScenarios();
    final practicedTitles =
        widget.controller.decisions.map((d) => d.topicTitle).toSet();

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
                '${widget.controller.scenarios.length} real-world English speaking & writing lessons with phrase frameworks and tone coaching.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  FilledButton.tonalIcon(
                    key: const ValueKey('comm-start-guided-btn'),
                    onPressed: scenarios.isEmpty
                        ? null
                        : () => _openLesson(context, scenarios, 0),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text(
                      'Start Guided Practice (${scenarios.length} lessons)',
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            VocabularyScreen(controller: widget.controller),
                      ),
                    ),
                    icon: const Icon(Icons.translate_rounded, size: 18),
                    label: Text(
                      'Open Vocabulary (${widget.controller.vocabularyWords.length} words)',
                    ),
                  ),
                  OutlinedButton.icon(
                    key: const ValueKey('comm-open-writing-btn'),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            WritingLabScreen(controller: widget.controller),
                      ),
                    ),
                    icon: const Icon(Icons.edit_note_rounded, size: 18),
                    label: const Text('Writing Lab'),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextField(
                key: const ValueKey('comm-search-field'),
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  hintText: 'Search email, meeting, interview, feedback...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                          icon: const Icon(Icons.close_rounded),
                        ),
                  filled: true,
                  fillColor: scheme.surfaceContainerLow,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: scheme.outlineVariant),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: scheme.outlineVariant),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: const Text('All Contexts'),
                        selected: _selectedContext == null,
                        onSelected: (_) =>
                            setState(() => _selectedContext = null),
                      ),
                    ),
                    ...contexts.map(
                      (ctx) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(ctx),
                          selected: _selectedContext == ctx,
                          onSelected: (_) =>
                              setState(() => _selectedContext = ctx),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (scenarios.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      'No communication lessons match your filter.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                )
              else
                ...List.generate(scenarios.length, (index) {
                  final scenario = scenarios[index];
                  final isPracticed = practicedTitles.contains(scenario.title);

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Card(
                      child: InkWell(
                        onTap: () => _openLesson(context, scenarios, index),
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
                                      '${scenario.registerTag} • ${scenario.keyPhrases.length} phrases',
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                  if (isPracticed)
                                    Icon(
                                      Icons.check_circle_rounded,
                                      size: 18,
                                      color: semantic.success,
                                    )
                                  else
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
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }
}

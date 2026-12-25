import 'package:flutter/material.dart';

import '../models/grammar_models.dart';
import '../state/grammora_controller.dart';
import '../widgets/topic_card.dart';
import 'grammar_quiz_hub_screen.dart';
import 'grammar_quiz_screen.dart';
import 'lesson_detail_screen.dart';

/// Grammar topic directory with search, level/category filters, and full lessons.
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
  final _searchController = TextEditingController();
  GrammarLevel? _selectedLevel;
  String? _selectedCategory;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<String> _categories() {
    final seen = <String>{};
    for (final topic in widget.controller.topics) {
      seen.add(topic.category);
    }
    return seen.toList();
  }

  List<GrammarTopic> _filteredTopics() {
    final normalized = _query.trim().toLowerCase();
    return widget.controller.topics.where((topic) {
      if (_selectedLevel != null && topic.level != _selectedLevel) {
        return false;
      }
      if (_selectedCategory != null && topic.category != _selectedCategory) {
        return false;
      }
      if (normalized.isEmpty) return true;
      final inHeader = topic.title.toLowerCase().contains(normalized) ||
          topic.category.toLowerCase().contains(normalized) ||
          topic.summary.toLowerCase().contains(normalized);
      if (inHeader) return true;
      return topic.rules.any(
        (rule) =>
            rule.heading.toLowerCase().contains(normalized) ||
            rule.explanation.toLowerCase().contains(normalized),
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final categories = _categories();
    final topics = _filteredTopics();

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
                '${widget.controller.topics.length} topics with simple explanations, examples, and quick tips.',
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
                    key: const ValueKey('grammar-mixed-practice-btn'),
                    onPressed: () {
                      final filteredIds = topics.map((t) => t.id).toSet();
                      final subset = widget.controller.questions
                          .where((q) => filteredIds.contains(q.topicId))
                          .take(5)
                          .toList();
                      final drillQuestions = subset.isNotEmpty
                          ? subset
                          : widget.controller.questions.take(5).toList();
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => GrammarQuizScreen(
                            title: 'Mixed Grammar Practice',
                            questions: drillQuestions,
                            controller: widget.controller,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Start 5-Question Mixed Practice'),
                  ),
                  OutlinedButton.icon(
                    key: const ValueKey('grammar-quiz-hub-btn'),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            GrammarQuizHubScreen(controller: widget.controller),
                      ),
                    ),
                    icon: const Icon(Icons.quiz_outlined),
                    label: const Text('All MCQ Quizzes'),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextField(
                key: const ValueKey('grammar-search-field'),
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  hintText:
                      'Search nouns, pronouns, verbs, tenses, adjectives...',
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
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: const Text('All Topics'),
                        selected: _selectedCategory == null,
                        onSelected: (_) =>
                            setState(() => _selectedCategory = null),
                      ),
                    ),
                    ...categories.map(
                      (category) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(category),
                          selected: _selectedCategory == category,
                          onSelected: (_) =>
                              setState(() => _selectedCategory = category),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (topics.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      'No grammar topics match your current filter. Try clearing the search or category chip.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                )
              else
                ...topics.map(
                  (topic) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: TopicCard(
                      topic: topic,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => LessonDetailScreen(
                            topic: topic,
                            controller: widget.controller,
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
}

import 'dart:async';

import 'package:flutter/material.dart';

import '../models/grammar_models.dart';
import '../models/learning_record.dart';
import '../state/grammora_controller.dart';
import '../theme/app_theme.dart';

class _QuizAttempt {
  const _QuizAttempt({
    required this.question,
    required this.selectedOptionIndex,
    required this.isCorrect,
  });

  final GrammarQuestion question;
  final int selectedOptionIndex;
  final bool isCorrect;
}

/// Interactive multiple-choice grammar quiz with optional timer and review.
class GrammarQuizScreen extends StatefulWidget {
  const GrammarQuizScreen({
    super.key,
    required this.title,
    required this.questions,
    required this.controller,
    this.secondsPerQuestion,
  });

  final String title;
  final List<GrammarQuestion> questions;
  final GrammoraController controller;
  final int? secondsPerQuestion;

  @override
  State<GrammarQuizScreen> createState() => _GrammarQuizScreenState();
}

class _GrammarQuizScreenState extends State<GrammarQuizScreen> {
  final _noteController = TextEditingController();
  final List<_QuizAttempt> _attempts = [];

  int _currentIndex = 0;
  int? _selectedOptionIndex;
  bool _hasSubmitted = false;
  bool _showHint = false;
  bool _isCompleted = false;
  bool _reviewMissedOnly = false;
  bool _timedOut = false;
  LearningDecision? _lastSavedDecision;

  Timer? _timer;
  int _remainingSeconds = 0;
  int _elapsedSeconds = 0;

  @override
  void initState() {
    super.initState();
    _startTimerIfEnabled();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _noteController.dispose();
    super.dispose();
  }

  void _startTimerIfEnabled() {
    _timer?.cancel();
    _elapsedSeconds = 0;
    _timedOut = false;
    final perQ = widget.secondsPerQuestion;
    if (perQ == null) return;

    _remainingSeconds = perQ * widget.questions.length;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _isCompleted) {
        timer.cancel();
        return;
      }
      setState(() {
        _elapsedSeconds++;
        if (_remainingSeconds > 0) {
          _remainingSeconds--;
        }
        if (_remainingSeconds == 0) {
          _timedOut = true;
          _completeQuiz();
        }
      });
    });
  }

  GrammarQuestion get _currentQuestion => widget.questions[_currentIndex];

  String _formatDuration(int seconds) {
    final mins = (seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  String _previewSentence(GrammarQuestion question) {
    if (_selectedOptionIndex == null) return question.sentenceWithBlank;
    final chosen = question.options[_selectedOptionIndex!];
    if (question.sentenceWithBlank.contains('____') && !chosen.contains('/')) {
      return question.sentenceWithBlank.replaceFirst('____', '[$chosen]');
    }
    return question.sentenceWithBlank;
  }

  Future<void> _submitAnswer() async {
    final chosenIndex = _selectedOptionIndex;
    if (chosenIndex == null || _hasSubmitted) return;

    final question = _currentQuestion;
    final isCorrect = chosenIndex == question.correctIndex;
    final saved = await widget.controller.recordGrammarDecision(
      question: question,
      selectedOptionIndex: chosenIndex,
      userNote: _noteController.text.trim(),
    );

    if (!mounted) return;
    setState(() {
      _hasSubmitted = true;
      _lastSavedDecision = saved;
      _attempts.add(
        _QuizAttempt(
          question: question,
          selectedOptionIndex: chosenIndex,
          isCorrect: isCorrect,
        ),
      );
    });
  }

  Future<void> _completeQuiz() async {
    _timer?.cancel();
    if (_isCompleted) return;

    final correctCount = _attempts.where((a) => a.isCorrect).length;
    setState(() {
      _isCompleted = true;
    });

    await widget.controller.recordQuizResult(
      quizTitle: widget.title,
      correctCount: correctCount,
      totalCount: widget.questions.length,
      durationSeconds: _elapsedSeconds,
      timed: widget.secondsPerQuestion != null,
    );
  }

  Future<void> _nextStep() async {
    if (_currentIndex + 1 >= widget.questions.length) {
      await _completeQuiz();
      return;
    }
    setState(() {
      _currentIndex++;
      _selectedOptionIndex = null;
      _hasSubmitted = false;
      _showHint = false;
      _lastSavedDecision = null;
      _noteController.clear();
    });
  }

  void _restart() {
    setState(() {
      _attempts.clear();
      _currentIndex = 0;
      _selectedOptionIndex = null;
      _hasSubmitted = false;
      _showHint = false;
      _isCompleted = false;
      _reviewMissedOnly = false;
      _lastSavedDecision = null;
      _noteController.clear();
    });
    _startTimerIfEnabled();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = theme.extension<GrammoraSemanticColors>()!;
    final correctCount = _attempts.where((a) => a.isCorrect).length;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          if (widget.secondsPerQuestion != null && !_isCompleted)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: _remainingSeconds <= 15
                        ? scheme.errorContainer
                        : scheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.timer_outlined,
                        size: 16,
                        color: _remainingSeconds <= 15
                            ? scheme.onErrorContainer
                            : scheme.onSecondaryContainer,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _formatDuration(_remainingSeconds),
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                          color: _remainingSeconds <= 15
                              ? scheme.onErrorContainer
                              : scheme.onSecondaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: _isCompleted
                ? _buildSummaryView(theme, scheme, semantic, correctCount)
                : _buildQuestionView(theme, scheme, semantic, correctCount),
          ),
        ),
      ),
    );
  }

  Widget _buildQuestionView(
    ThemeData theme,
    ColorScheme scheme,
    GrammoraSemanticColors semantic,
    int correctCount,
  ) {
    final question = _currentQuestion;
    final progress = (_currentIndex + (_hasSubmitted ? 1 : 0)) /
        widget.questions.length.clamp(1, 100);
    final isCorrect = _selectedOptionIndex == question.correctIndex;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
      children: [
        Row(
          children: [
            Text(
              'Question ${_currentIndex + 1} of ${widget.questions.length}',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'Score: $correctCount/${_attempts.length}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: scheme.onPrimaryContainer,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 7,
            backgroundColor: scheme.surfaceContainerHighest,
          ),
        ),
        const SizedBox(height: 18),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  question.topicTitle,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  question.prompt,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: scheme.outlineVariant),
                  ),
                  child: Text(
                    _previewSentence(question),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      height: 1.4,
                    ),
                  ),
                ),
                if (question.hint.isNotEmpty && !_hasSubmitted) ...[
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      key: const ValueKey('quiz-hint-toggle'),
                      onPressed: () => setState(() => _showHint = !_showHint),
                      icon: const Icon(Icons.lightbulb_outline_rounded, size: 18),
                      label: Text(_showHint ? 'Hide Hint' : 'Show Rule Hint'),
                    ),
                  ),
                  if (_showHint)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: semantic.warningContainer.withAlpha(140),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Hint: ${question.hint}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
                const SizedBox(height: 14),
                ...List.generate(question.options.length, (idx) {
                  final letter = String.fromCharCode(65 + idx);
                  final isSelected = _selectedOptionIndex == idx;
                  final isRightOption = idx == question.correctIndex;

                  Color bg = scheme.surfaceContainerLow;
                  Color border = scheme.outlineVariant;
                  if (_hasSubmitted) {
                    if (isRightOption) {
                      bg = semantic.successContainer;
                      border = semantic.success;
                    } else if (isSelected) {
                      bg = scheme.errorContainer;
                      border = scheme.error;
                    }
                  } else if (isSelected) {
                    bg = scheme.primaryContainer.withAlpha(150);
                    border = scheme.primary;
                  }

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: InkWell(
                      onTap: _hasSubmitted
                          ? null
                          : () => setState(() => _selectedOptionIndex = idx),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: border,
                            width: isSelected ? 1.8 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 13,
                              backgroundColor: isSelected
                                  ? scheme.primary
                                  : scheme.surfaceContainerHighest,
                              child: Text(
                                letter,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: isSelected
                                      ? scheme.onPrimary
                                      : scheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                question.options[idx],
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            if (_hasSubmitted && isRightOption)
                              Icon(
                                Icons.check_circle_rounded,
                                color: semantic.success,
                                size: 20,
                              )
                            else if (_hasSubmitted && isSelected)
                              Icon(
                                Icons.cancel_rounded,
                                color: scheme.error,
                                size: 20,
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
                if (!_hasSubmitted) ...[
                  const SizedBox(height: 6),
                  TextField(
                    controller: _noteController,
                    maxLines: 1,
                    decoration: InputDecoration(
                      hintText: 'Optional takeaway note for your Journal...',
                      prefixIcon: const Icon(Icons.edit_note_rounded),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      key: const ValueKey('quiz-check-btn'),
                      onPressed:
                          _selectedOptionIndex == null ? null : _submitAnswer,
                      child: const Text('Check Answer'),
                    ),
                  ),
                ] else ...[
                  const SizedBox(height: 10),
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
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                isCorrect
                                    ? 'Correct! Decision saved.'
                                    : 'Good practice — preferred: "${question.correctChoice}"',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: isCorrect
                                      ? semantic.success
                                      : semantic.warning,
                                ),
                              ),
                            ),
                            if (_lastSavedDecision != null)
                              ListenableBuilder(
                                listenable: widget.controller,
                                builder: (context, _) {
                                  final current = widget.controller.decisions
                                      .firstWhere(
                                    (d) => d.id == _lastSavedDecision!.id,
                                    orElse: () => _lastSavedDecision!,
                                  );
                                  return IconButton(
                                    onPressed: () => widget.controller
                                        .toggleBookmark(current.id),
                                    tooltip: 'Bookmark rule',
                                    icon: Icon(
                                      current.bookmarked
                                          ? Icons.bookmark_rounded
                                          : Icons.bookmark_border_rounded,
                                    ),
                                  );
                                },
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          question.ruleExplanation,
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: 6),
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
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      key: const ValueKey('quiz-next-btn'),
                      onPressed: _nextStep,
                      icon: const Icon(Icons.arrow_forward_rounded),
                      label: Text(
                        _currentIndex + 1 >= widget.questions.length
                            ? 'Finish & View Summary'
                            : 'Next Question',
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryView(
    ThemeData theme,
    ColorScheme scheme,
    GrammoraSemanticColors semantic,
    int correctCount,
  ) {
    final total = widget.questions.length;
    final accuracy = total == 0 ? 0 : ((correctCount / total) * 100).round();
    final visibleAttempts = _reviewMissedOnly
        ? _attempts.where((a) => !a.isCorrect).toList()
        : _attempts;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [semantic.heroStart, semantic.heroEnd],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _timedOut ? 'Time Up — Quiz Complete' : 'Practice Complete',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'You scored $correctCount out of $total ($accuracy% accuracy). All choices are saved in your Learning Journal.',
                style: TextStyle(
                  color: Colors.white.withAlpha(230),
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: Text('Question Review', style: theme.textTheme.titleLarge),
            ),
            ChoiceChip(
              label: const Text('Missed Only'),
              selected: _reviewMissedOnly,
              onSelected: (selected) =>
                  setState(() => _reviewMissedOnly = selected),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (visibleAttempts.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                _reviewMissedOnly
                    ? 'Zero mistakes in this quiz — great accuracy!'
                    : 'No questions answered before time expired.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          )
        else
          ...visibleAttempts.map(
            (attempt) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        attempt.isCorrect
                            ? Icons.check_circle_rounded
                            : Icons.info_rounded,
                        color: attempt.isCorrect
                            ? semantic.success
                            : semantic.warning,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              attempt.question.sentenceWithBlank,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Your answer: ${attempt.question.options[attempt.selectedOptionIndex]} • Preferred: ${attempt.question.correctChoice}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _restart,
                icon: const Icon(Icons.replay_rounded),
                label: const Text('Practice Again'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Done'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

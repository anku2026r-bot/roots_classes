import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../controllers/test_series_controller.dart';
import '../../models/question_model.dart';
import '../widgets/custom_button.dart';
import '../widgets/empty_state.dart';
import 'test_result_screen.dart';

class TestAttemptScreen extends StatefulWidget {
  const TestAttemptScreen({super.key});

  @override
  State<TestAttemptScreen> createState() => _TestAttemptScreenState();
}

class _TestAttemptScreenState extends State<TestAttemptScreen> {
  late final TestSeriesController _controller;
  bool _wasSubmitting = false;

  @override
  void initState() {
    super.initState();
    _controller = context.read<TestSeriesController>();
    _controller.addListener(_onControllerChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    super.dispose();
  }

  /// Handles the end of a submission, whether the student pressed Final Submit
  /// or the clock ran out.
  void _onControllerChanged() {
    final finished = _wasSubmitting && !_controller.isSubmitting;
    _wasSubmitting = _controller.isSubmitting;
    if (!finished || !mounted) return;

    final result = _controller.lastResult;
    if (result != null) {
      final navigator = Navigator.of(context);
      final examRoute = ModalRoute.of(context);
      // Close the confirmation dialog if it was open when time ran out.
      navigator.popUntil((route) => route == examRoute || route.isFirst);
      navigator.pushReplacement(
        MaterialPageRoute(builder: (_) => TestResultScreen(result: result)),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _controller.errorMessage ??
                'Your answers were not submitted. Please try again.',
          ),
        ),
      );
    }
  }

  static String _two(int n) => n.toString().padLeft(2, '0');

  static String _formatTime(int seconds) {
    final h = seconds ~/ 3600;
    final rest = '${_two(seconds % 3600 ~/ 60)}:${_two(seconds % 60)}';
    return h > 0 ? '$h:$rest' : rest;
  }

  /// [canLeave] adds a way out without submitting, for the back button.
  void _showSubmitConfirmation(BuildContext context, {bool canLeave = false}) {
    final controller = context.read<TestSeriesController>();
    final totalQ = controller.activeQuestions.length;
    final answered = controller.userAnswers.length;
    final marked = controller.markedForReview.length;
    final unattempted = totalQ - answered;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          canLeave ? 'Leave the test?' : 'Submit the test?',
          style: ctx.title.copyWith(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              canLeave
                  ? 'Your answers are lost if you leave without submitting.'
                  : 'You cannot change your answers after submitting.',
              style: ctx.label.copyWith(fontWeight: FontWeight.w400, height: 1.4),
            ),
            const SizedBox(height: AppSpace.md),
            _buildSummaryRow(ctx, 'Questions', '$totalQ'),
            _buildSummaryRow(ctx, 'Answered', '$answered', color: AppColors.success),
            _buildSummaryRow(ctx, 'Marked for review', '$marked', color: AppColors.warning),
            _buildSummaryRow(ctx, 'Not answered', '$unattempted', color: AppColors.error),
          ],
        ),
        actions: [
          if (canLeave)
            TextButton(
              style: TextButton.styleFrom(foregroundColor: AppColors.error),
              onPressed: () {
                Navigator.pop(ctx);
                controller.abandonExam();
                Navigator.pop(context);
              },
              child: const Text('Leave without submitting'),
            ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Back to test'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              controller.submitExam();
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }

  static Widget _buildSummaryRow(
    BuildContext context,
    String label,
    String value, {
    Color? color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.xxs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: context.label.copyWith(fontWeight: FontWeight.w400),
            ),
          ),
          const SizedBox(width: AppSpace.sm),
          Text(
            value,
            style: context.label
                .copyWith(fontWeight: FontWeight.bold, color: color)
                .tabular,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // No `watch` here. A watch rebuilt this whole screen - question text, all
    // four option tiles and the palette grid - on every controller notify,
    // which includes every single answer tap. Each value below is selected on
    // its own instead, and the countdown is not read here at all.
    //
    // Every select runs before the early return, so the same dependencies are
    // registered on every build.
    final examTitle = context.select<TestSeriesController, String?>(
      (c) => c.activeTest?.title,
    );
    // QuestionModel has no custom ==, so this compares by identity. The
    // question list is only ever replaced wholesale in startExam, so identity
    // is exactly the right test: a new question means a real rebuild.
    final currentQ = context.select<TestSeriesController, QuestionModel?>(
      (c) => c.currentQuestion,
    );
    final questionCount = context.select<TestSeriesController, int>(
      (c) => c.activeQuestions.length,
    );
    final currentIndex = context.select<TestSeriesController, int>(
      (c) => c.currentQuestionIndex,
    );

    final controller = context.read<TestSeriesController>();

    if (currentQ == null || questionCount == 0) {
      // Always give this branch an app bar. Without one a failed paper fetch
      // left the student on a bare spinner with no way back. The back arrow it
      // implies is that way back.
      final activeTest = controller.activeTest;

      return Scaffold(
        appBar: AppBar(
          title: Text(
            examTitle ?? 'Test',
            style: context.subtitle,
          ),
        ),
        // A paper with no questions is not an exam. The spinner stays while the
        // questions are still on their way; after that this says plainly that
        // there is nothing to sit, rather than spinning for ever or presenting
        // an empty paper with a running clock.
        //
        // This Selector is only built on this path, so the narrow selects above
        // are untouched.
        body: Selector<TestSeriesController, (bool, String?)>(
          selector: (_, c) => (c.isLoading, c.errorMessage),
          builder: (context, state, _) {
            final (isLoading, errorMessage) = state;

            if (isLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (errorMessage != null) {
              return EmptyState(
                icon: Icons.error_outline_rounded,
                title: errorMessage,
                isError: true,
                actionLabel: activeTest == null ? null : 'Try Again',
                onAction: activeTest == null
                    ? null
                    : () => controller.startExam(activeTest),
              );
            }
            return EmptyState(
              icon: Icons.quiz_outlined,
              title: 'This paper has no questions yet',
              message:
                  'Nothing has been added to it, so there is nothing to attempt. Go back and try another test.',
              actionLabel: activeTest == null ? null : 'Try Again',
              onAction: activeTest == null
                  ? null
                  : () => controller.startExam(activeTest),
            );
          },
        ),
      );
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _showSubmitConfirmation(context, canLeave: true);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.close_rounded),
            tooltip: 'Leave test',
            onPressed: () => _showSubmitConfirmation(context, canLeave: true),
          ),
          titleSpacing: 0,
          title: Text(
            examTitle ?? 'Test',
            style: context.label.copyWith(fontWeight: FontWeight.w600),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          actions: [
            // The countdown has its own ValueNotifier, so this badge - and
            // nothing else - rebuilds once a second.
            if (controller.isTimed)
              ValueListenableBuilder<int>(
                valueListenable: controller.remainingTime,
                builder: (context, seconds, _) {
                  final tone =
                      seconds < 300 ? AppColors.error : context.colors.primary;
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpace.md,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: tone.withValues(alpha: context.isDark ? 0.22 : 0.1),
                      borderRadius: AppRadii.pillAll,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.timer_outlined, size: 16, color: tone),
                        const SizedBox(width: AppSpace.xs),
                        Text(
                          _formatTime(seconds),
                          style: context.label
                              .copyWith(
                                fontWeight: FontWeight.w700,
                                color: tone,
                              )
                              .tabular,
                        ),
                      ],
                    ),
                  );
                },
              ),
            Builder(
              builder: (ctx) => IconButton(
                icon: const Icon(Icons.grid_view_rounded),
                tooltip: 'All questions',
                onPressed: () => Scaffold.of(ctx).openEndDrawer(),
              ),
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(4),
            child: LinearProgressIndicator(
              value: (currentIndex + 1) / questionCount,
              minHeight: 4,
            ),
          ),
        ),
        // The palette is only built while the drawer is open.
        endDrawer: _QuestionPaletteDrawer(
          onSubmit: () => _showSubmitConfirmation(context),
        ),
        body: SingleChildScrollView(
          // A new question starts at its top, not where the last one was left.
          key: ValueKey(currentQ.id),
          padding: const EdgeInsets.all(AppSpace.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Question ${currentIndex + 1} of $questionCount',
                      style: context.label
                          .copyWith(fontWeight: FontWeight.w700)
                          .tabular,
                    ),
                  ),
                  Text(
                    [
                      '+${_marksText(currentQ.marksPositive)}',
                      if (currentQ.marksNegative > 0)
                        '−${_marksText(currentQ.marksNegative)}',
                    ].join(' / '),
                    style: context.caption
                        .copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.success,
                        )
                        .tabular,
                  ),
                ],
              ),
              if (currentQ.section.trim().isNotEmpty)
                Text(currentQ.section, style: context.caption),
              const SizedBox(height: AppSpace.lg),
              if (currentQ.questionText.trim().isNotEmpty)
                Text(
                  currentQ.questionText,
                  style: context.body.copyWith(
                    fontSize: 15,
                    height: 1.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              if ((currentQ.imageUrl ?? '').trim().isNotEmpty) ...[
                const SizedBox(height: AppSpace.md),
                Image.network(
                  currentQ.imageUrl!,
                  errorBuilder: (_, _, _) => Text(
                    'The picture for this question did not load.',
                    style: context.caption,
                  ),
                ),
              ],
              const SizedBox(height: AppSpace.xl),
              if (currentQ.options.isEmpty)
                Text(
                  'No answer options were provided for this question.',
                  style: context.bodyMuted,
                ),
              // Tapping an answer repaints these tiles and nothing else.
              Selector<TestSeriesController, int?>(
                selector: (_, c) => c.userAnswers[currentQ.id],
                builder: (context, selected, _) => Column(
                  children: [
                    for (final (i, option) in currentQ.options.indexed)
                      _OptionTile(
                        option: option,
                        isSelected: selected == i,
                        onTap: () => controller.selectAnswer(currentQ.id, i),
                      ),
                  ],
                ),
              ),
              Selector<TestSeriesController, ({bool hasAnswer, bool isMarked})>(
                selector: (_, c) => (
                  hasAnswer: c.userAnswers.containsKey(currentQ.id),
                  isMarked: c.markedForReview.contains(currentQ.id),
                ),
                builder: (context, flags, _) => Wrap(
                  spacing: AppSpace.sm,
                  children: [
                    TextButton.icon(
                      onPressed: () =>
                          controller.toggleMarkForReview(currentQ.id),
                      style: TextButton.styleFrom(
                        foregroundColor: flags.isMarked
                            ? AppColors.warning
                            : context.palette.textSecondary,
                      ),
                      icon: Icon(
                        flags.isMarked
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        size: 18,
                      ),
                      label: Text(
                        flags.isMarked ? 'Marked for review' : 'Mark for review',
                      ),
                    ),
                    if (flags.hasAnswer)
                      TextButton(
                        onPressed: () => controller.clearAnswer(currentQ.id),
                        style: TextButton.styleFrom(
                          foregroundColor: context.palette.textSecondary,
                        ),
                        child: const Text('Clear answer'),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: DecoratedBox(
          decoration: BoxDecoration(
            color: context.palette.surface,
            border: Border(top: BorderSide(color: context.palette.border)),
          ),
          child: SafeArea(
            minimum: const EdgeInsets.all(AppSpace.md),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: currentIndex > 0 ? controller.previousQuestion : null,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, AppSizes.button),
                    ),
                    child: const Text('Previous', maxLines: 1),
                  ),
                ),
                const SizedBox(width: AppSpace.md),
                Expanded(
                  flex: 2,
                  child: Selector<TestSeriesController, bool>(
                    selector: (_, c) => c.isSubmitting,
                    builder: (context, isSubmitting, _) {
                      final isLast = currentIndex == questionCount - 1;
                      return CustomButton(
                        text: isLast ? 'Submit test' : 'Next',
                        height: AppSizes.button,
                        isLoading: isSubmitting,
                        onPressed: isLast
                            ? () => _showSubmitConfirmation(context)
                            : controller.nextQuestion,
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _marksText(double v) =>
      v == v.roundToDouble() ? '${v.toInt()}' : '$v';
}

class _OptionTile extends StatelessWidget {
  final QuestionOptionModel option;
  final bool isSelected;
  final VoidCallback onTap;

  const _OptionTile({
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final accent = context.colors.primary;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.md),
      child: Semantics(
        selected: isSelected,
        button: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadii.mdAll,
          child: AnimatedContainer(
            duration: AppMotion.fast,
            padding: const EdgeInsets.all(AppSpace.md),
            decoration: BoxDecoration(
              color: isSelected
                  ? context.palette.primarySoft
                  : context.palette.card,
              borderRadius: AppRadii.mdAll,
              border: Border.all(
                color: isSelected ? accent : context.palette.border,
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor:
                      isSelected ? accent : context.palette.inputFill,
                  child: Text(
                    option.label,
                    style: context.label.copyWith(
                      fontWeight: FontWeight.w700,
                      color: isSelected
                          ? Colors.white
                          : context.palette.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpace.md),
                Expanded(
                  child: Text(
                    option.text,
                    style: context.body,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Every question at a glance, in the end drawer.
class _QuestionPaletteDrawer extends StatelessWidget {
  final VoidCallback onSubmit;

  const _QuestionPaletteDrawer({required this.onSubmit});

  @override
  Widget build(BuildContext context) {
    // A watch is right here: this build only runs while the drawer is open.
    final controller = context.watch<TestSeriesController>();
    final questions = controller.activeQuestions;

    return Drawer(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'All questions',
                style: context.title.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: AppSpace.md),
              Wrap(
                spacing: AppSpace.lg,
                runSpacing: AppSpace.xs,
                children: [
                  const _LegendItem(
                    label: 'Answered',
                    color: AppColors.success,
                  ),
                  const _LegendItem(
                    label: 'For review',
                    color: AppColors.warning,
                  ),
                  _LegendItem(
                    label: 'Not answered',
                    color: context.palette.border,
                  ),
                ],
              ),
              const SizedBox(height: AppSpace.lg),
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 5,
                    mainAxisSpacing: AppSpace.sm,
                    crossAxisSpacing: AppSpace.sm,
                  ),
                  itemCount: questions.length,
                  itemBuilder: (context, i) {
                    final id = questions[i].id;
                    final isAnswered = controller.userAnswers.containsKey(id);
                    final isMarked = controller.markedForReview.contains(id);
                    final isCurrent = controller.currentQuestionIndex == i;
                    // Review wins, so an answered question the student wants to
                    // come back to is still easy to find.
                    final fill = isMarked
                        ? AppColors.warning
                        : isAnswered
                            ? AppColors.success
                            : context.palette.inputFill;

                    return InkWell(
                      borderRadius: AppRadii.smAll,
                      onTap: () {
                        controller.goToQuestion(i);
                        Navigator.pop(context);
                      },
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: fill,
                          borderRadius: AppRadii.smAll,
                          border: isCurrent
                              ? Border.all(
                                  color: context.colors.primary,
                                  width: 2.5,
                                )
                              : null,
                        ),
                        child: Text(
                          '${i + 1}',
                          style: context.label
                              .copyWith(
                                fontWeight: FontWeight.w700,
                                color: isMarked || isAnswered
                                    ? Colors.white
                                    : context.palette.textPrimary,
                              )
                              .tabular,
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSpace.md),
              CustomButton(
                text: 'Submit test',
                height: AppSizes.button,
                onPressed: () {
                  Navigator.pop(context);
                  onSubmit();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One dot and label in the palette legend.
class _LegendItem extends StatelessWidget {
  final String label;
  final Color color;

  const _LegendItem({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(radius: 5, backgroundColor: color),
        const SizedBox(width: AppSpace.xs),
        Text(label, style: context.caption),
      ],
    );
  }
}

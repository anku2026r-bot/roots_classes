import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../controllers/test_series_controller.dart';
import '../../models/question_model.dart';
import '../widgets/empty_state.dart';
import 'test_result_screen.dart';

class TestAttemptScreen extends StatelessWidget {
  const TestAttemptScreen({super.key});

  String _formatTime(int seconds) {
    final int m = seconds ~/ 60;
    final int s = seconds % 60;
    final String mm = m < 10 ? '0$m' : '$m';
    final String ss = s < 10 ? '0$s' : '$s';
    return '$mm:$ss';
  }

  void _showSubmitConfirmation(BuildContext context) {
    final controller = context.read<TestSeriesController>();
    final totalQ = controller.activeQuestions.length;
    final answered = controller.userAnswers.length;
    final marked = controller.markedForReview.length;
    final unattempted = totalQ - answered;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Submit Test Paper?',
          style: ctx.title.copyWith(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Are you sure you want to finish the examination? You will not be able to change your answers.',
              style: ctx.label.copyWith(fontWeight: FontWeight.w400, height: 1.4),
            ),
            const SizedBox(height: AppSpace.md),
            _buildSummaryRow(ctx, 'Total Questions:', '$totalQ'),
            _buildSummaryRow(ctx, 'Answered:', '$answered', color: AppColors.success),
            _buildSummaryRow(ctx, 'Marked for Review:', '$marked', color: AppColors.warning),
            _buildSummaryRow(ctx, 'Unattempted:', '$unattempted', color: AppColors.error),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Back to Test'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              final result = await controller.submitExam();
              if (context.mounted && result != null) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => TestResultScreen(result: result)),
                );
              }
            },
            child: const Text('Final Submit'),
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
            examTitle ?? 'CBT Examination',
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
          _showSubmitConfirmation(context);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          elevation: 1,
          title: Text(
            examTitle ?? 'CBT Examination',
            style: context.subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          actions: [
            // Timer Badge.
            //
            // The countdown lives on its own ValueNotifier, so this badge - and
            // nothing else - rebuilds once a second.
            ValueListenableBuilder<int>(
              valueListenable: controller.remainingTime,
              builder: (context, remainingSeconds, _) {
                final isTimeLow = remainingSeconds < 300;

                return Container(
                  margin: const EdgeInsets.symmetric(vertical: AppSpace.sm),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.md,
                    vertical: AppSpace.xs,
                  ),
                  decoration: BoxDecoration(
                    color: isTimeLow
                        ? AppColors.errorLight
                        : AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: AppRadii.lgAll,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.timer_rounded,
                        size: 16,
                        color: isTimeLow ? AppColors.error : AppColors.primary,
                      ),
                      const SizedBox(width: AppSpace.xs),
                      Text(
                        _formatTime(remainingSeconds),
                        // Tabular figures: the countdown must not jiggle as the
                        // digits tick over.
                        style: context.label
                            .copyWith(
                              fontWeight: FontWeight.bold,
                              color: isTimeLow
                                  ? AppColors.error
                                  : AppColors.primary,
                            )
                            .tabular,
                      ),
                    ],
                  ),
                );
              },
            ),
            // Question Palette Drawer button
            Builder(
              builder: (ctx) => IconButton(
                icon: const Icon(Icons.grid_view_rounded),
                tooltip: 'Question Palette',
                onPressed: () => Scaffold.of(ctx).openEndDrawer(),
              ),
            ),
          ],
        ),
        // A const widget, so the palette grid is only built when the drawer is
        // actually opened. A closed DrawerController does not build its child.
        endDrawer: const _QuestionPaletteDrawer(),
        body: Column(
          children: [
            // Question Header Bar
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.xl,
                vertical: AppSpace.md,
              ),
              color: context.palette.inputFill,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Question ${currentIndex + 1} of $questionCount',
                    style: context.label
                        .copyWith(fontWeight: FontWeight.bold)
                        .tabular,
                  ),
                  const SizedBox(width: AppSpace.sm),
                  // A long section name must shrink rather than overflow.
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.sm,
                        vertical: AppSpace.xxs,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: AppRadii.smAll,
                      ),
                      child: Text(
                        currentQ.section,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.caption.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpace.sm),
                  Text(
                    '+${currentQ.marksPositive.toInt()} / -${currentQ.marksNegative.toInt()}',
                    style: context.caption
                        .copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.success,
                        )
                        .tabular,
                  ),
                ],
              ),
            ),

            // Question Content & Options
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpace.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Question Text - nothing printed when the server sent none.
                    if (currentQ.questionText.trim().isNotEmpty)
                      Text(
                        currentQ.questionText,
                        style: context.body.copyWith(
                          fontSize: 16,
                          height: 1.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    const SizedBox(height: AppSpace.xl),

                    // A question with no options cannot be answered. Say so
                    // rather than leaving an unexplained blank space.
                    if (currentQ.options.isEmpty)
                      Text(
                        'No answer options were provided for this question.',
                        style: context.bodyMuted,
                      ),

                    // Options List.
                    //
                    // Selected option only: tapping an answer repaints these
                    // four tiles and nothing else on the screen.
                    Selector<TestSeriesController, int?>(
                      selector: (_, c) => c.userAnswers[currentQ.id],
                      builder: (context, selectedOption, _) {
                        return ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: currentQ.options.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: AppSpace.md),
                          itemBuilder: (context, optIdx) {
                            final option = currentQ.options[optIdx];
                            final isSelected = selectedOption == optIdx;

                            return InkWell(
                              onTap: () {
                                controller.selectAnswer(currentQ.id, optIdx);
                              },
                              borderRadius: AppRadii.mdAll,
                              child: AnimatedContainer(
                                duration: AppMotion.fast,
                                curve: AppMotion.enter,
                                padding: const EdgeInsets.all(AppSpace.md),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.primary.withValues(alpha: 0.08)
                                      : context.palette.card,
                                  borderRadius: AppRadii.mdAll,
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.primary
                                        : context.palette.border,
                                    width: isSelected ? 2 : 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 14,
                                      backgroundColor: isSelected
                                          ? AppColors.primary
                                          : context.palette.inputFill,
                                      child: Text(
                                        option.label,
                                        style: context.caption.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: isSelected
                                              ? Colors.white
                                              : context.palette.textPrimary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: AppSpace.md),
                                    Expanded(
                                      child: Text(
                                        option.text,
                                        style: context.label.copyWith(
                                          fontWeight: isSelected
                                              ? FontWeight.w600
                                              : FontWeight.w400,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                    const SizedBox(height: AppSpace.lg),

                    // Clear Response & Review Actions.
                    //
                    // Two booleans with working ==, so this row rebuilds only
                    // when the answer appears or disappears and when the review
                    // flag flips.
                    Selector<TestSeriesController,
                        ({bool hasAnswer, bool isMarked})>(
                      selector: (_, c) => (
                        hasAnswer: c.userAnswers.containsKey(currentQ.id),
                        isMarked: c.markedForReview.contains(currentQ.id),
                      ),
                      builder: (context, flags, _) {
                        final isMarked = flags.isMarked;

                        return Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            if (flags.hasAnswer)
                              TextButton.icon(
                                onPressed: () =>
                                    controller.clearAnswer(currentQ.id),
                                icon: const Icon(Icons.clear_rounded, size: 16),
                                label: const Text('Clear Response'),
                              )
                            else
                              const SizedBox.shrink(),
                            TextButton.icon(
                              onPressed: () =>
                                  controller.toggleMarkForReview(currentQ.id),
                              icon: Icon(
                                isMarked
                                    ? Icons.bookmark_rounded
                                    : Icons.bookmark_border_rounded,
                                color: isMarked ? AppColors.warning : null,
                                size: 18,
                              ),
                              label: Text(
                                isMarked
                                    ? 'Marked for Review'
                                    : 'Mark for Review',
                                style: context.label.copyWith(
                                  color: isMarked ? AppColors.warning : null,
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),

            // Bottom Navigation Footer
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.lg,
                vertical: AppSpace.md,
              ),
              decoration: BoxDecoration(
                color: context.palette.surface,
                border: Border(
                  top: BorderSide(color: context.palette.border),
                ),
              ),
              child: SafeArea(
                child: Row(
                  children: [
                    // Previous Button - each button takes an equal share, so
                    // three of them cannot overflow a narrow phone.
                    Expanded(
                      child: OutlinedButton(
                        onPressed: currentIndex > 0
                            ? () => controller.previousQuestion()
                            : null,
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpace.sm,
                            vertical: AppSpace.md,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: AppRadii.smAll,
                          ),
                        ),
                        child: const Text(
                          'Previous',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpace.sm),

                    // Submit Test Button
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => _showSubmitConfirmation(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpace.sm,
                            vertical: AppSpace.md,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: AppRadii.smAll,
                          ),
                        ),
                        child: const Text(
                          // 'Submit Paper' truncated to "Submit Pap..." in a
                          // three-button row on a 402pt phone. The confirm
                          // dialog that follows is titled "Submit Test Paper?",
                          // so nothing is lost by shortening the button.
                          'Submit',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpace.sm),

                    // Next / Save & Next Button
                    Expanded(
                      child: ElevatedButton(
                        onPressed: currentIndex < questionCount - 1
                            ? () => controller.nextQuestion()
                            : () => _showSubmitConfirmation(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpace.sm,
                            vertical: AppSpace.md,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: AppRadii.smAll,
                          ),
                        ),
                        child: Text(
                          currentIndex < questionCount - 1
                              ? 'Save & Next'
                              : 'Finish',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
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

/// The question navigation palette, in the end drawer.
///
/// This is its own widget so that Scaffold holds a `const` instance of it and
/// the grid inside is built only while the drawer is open. It used to be a
/// method call in the exam screen's build, so the whole grid - one tile per
/// question in the paper - was rebuilt behind a shut drawer on every rebuild of
/// the screen.
class _QuestionPaletteDrawer extends StatelessWidget {
  const _QuestionPaletteDrawer();

  @override
  Widget build(BuildContext context) {
    // A watch is right here: this build only runs while the drawer is open, and
    // then it does need the answer and review state for every question.
    final controller = context.watch<TestSeriesController>();
    final questions = controller.activeQuestions;

    return Drawer(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Question Navigation Palette', style: context.subtitle),
              const SizedBox(height: AppSpace.md),
              // Legend
              Wrap(
                spacing: AppSpace.md,
                runSpacing: AppSpace.xs,
                children: [
                  const _LegendItem(
                    label: 'Answered',
                    color: AppColors.success,
                  ),
                  const _LegendItem(
                    label: 'Review',
                    color: AppColors.warning,
                  ),
                  _LegendItem(
                    label: 'Not Visited',
                    color: context.palette.border,
                  ),
                ],
              ),
              const Divider(height: AppSpace.xl),
              // Grid of question numbers
              Expanded(
                child: GridView.builder(
                  // Four rows of tiles either side of the viewport, so dragging
                  // the palette of a long paper does not build as it scrolls.
                  cacheExtent: 240,
                  gridDelegate: const SliverSimpleGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 5,
                  ),
                  itemCount: questions.length,
                  itemBuilder: (context, idx) {
                    final q = questions[idx];
                    final isAnswered = controller.userAnswers.containsKey(q.id);
                    final isMarked = controller.markedForReview.contains(q.id);
                    final isCurrent = controller.currentQuestionIndex == idx;

                    Color bg = context.palette.inputFill;
                    Color fg = context.palette.textPrimary;

                    if (isAnswered) {
                      bg = AppColors.success;
                      fg = Colors.white;
                    } else if (isMarked) {
                      bg = AppColors.warning;
                      fg = Colors.white;
                    }

                    return InkWell(
                      onTap: () {
                        controller.goToQuestion(idx);
                        Navigator.pop(context);
                      },
                      child: Container(
                        margin: const EdgeInsets.all(AppSpace.xs),
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: AppRadii.smAll,
                          border: isCurrent
                              ? Border.all(color: AppColors.primary, width: 2.5)
                              : null,
                        ),
                        child: Center(
                          child: Text(
                            '${idx + 1}',
                            style: context.label
                                .copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: fg,
                                )
                                .tabular,
                          ),
                        ),
                      ),
                    );
                  },
                ),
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

class SliverSimpleGridDelegateWithFixedCrossAxisCount
    extends SliverGridDelegateWithFixedCrossAxisCount {
  const SliverSimpleGridDelegateWithFixedCrossAxisCount({
    required super.crossAxisCount,
  });
}

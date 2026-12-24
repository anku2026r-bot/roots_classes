import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../models/test_attempt_model.dart';
import '../widgets/app_card.dart';

class TestResultScreen extends StatelessWidget {
  final TestResultModel result;

  const TestResultScreen({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final questions = result.questionsAnalysis;
    return Scaffold(
      appBar: AppBar(title: const Text('Test result')),
      // Slivers, so a hundred-question paper builds only the cards on screen.
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.all(AppSpace.lg),
            sliver: SliverToBoxAdapter(child: _Summary(result: result)),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.lg,
              0,
              AppSpace.lg,
              AppSpace.xl,
            ),
            sliver: SliverList.separated(
              itemCount: questions.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpace.md),
              itemBuilder: (_, i) => _QuestionCard(qa: questions[i]),
            ),
          ),
        ],
      ),
    );
  }
}

/// "4", or "-0.25": marks as they are, never rounded away.
String _marks(double v) =>
    v == v.roundToDouble() ? '${v.toInt()}' : '${double.parse(v.toStringAsFixed(2))}';

class _Summary extends StatelessWidget {
  final TestResultModel result;

  const _Summary({required this.result});

  static String _duration(int seconds) {
    final h = seconds ~/ 3600, m = seconds % 3600 ~/ 60, s = seconds % 60;
    if (h > 0) return '${h}h ${m}m';
    return m > 0 ? '${m}m ${s}s' : '${s}s';
  }

  @override
  Widget build(BuildContext context) {
    final fraction = result.maxMarks > 0
        ? (result.totalScore / result.maxMarks).clamp(0.0, 1.0).toDouble()
        : 0.0;
    final muted = context.palette.textSecondary;

    // Rank and percentile need every other student's score, so they appear
    // only when the server sends them. An older attempt has no time recorded.
    final extras = [
      if (result.hasBreakdown)
        (
          'Accuracy',
          '${(100 * result.correctCount / (result.correctCount + result.incorrectCount)).round()}%',
        ),
      if (result.timeTakenSeconds > 0)
        ('Time taken', _duration(result.timeTakenSeconds)),
      if (result.rank > 0) ('Rank', '#${result.rank}'),
      if (result.rank > 0) ('Percentile', '${_marks(result.percentile)}%'),
    ];

    final counts = [
      if (result.hasBreakdown) ...[
        ('Correct', result.correctCount, AppColors.success),
        ('Wrong', result.incorrectCount, AppColors.error),
      ] else
        ('Answered', result.attemptedCount, AppColors.success),
      ('Skipped', result.unattemptedCount, muted),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          padding: const EdgeInsets.all(AppSpace.lg),
          radius: AppRadii.lg,
          child: Column(
            children: [
              Text(
                result.testTitle,
                textAlign: TextAlign.center,
                style: context.subtitle.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: AppSpace.md),
              SizedBox.square(
                dimension: 108,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: fraction,
                      strokeWidth: 8,
                      strokeCap: StrokeCap.round,
                    ),
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpace.lg),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _marks(result.totalScore),
                                style: context.display
                                    .copyWith(fontSize: 24)
                                    .tabular,
                              ),
                              Text(
                                'out of ${result.maxMarks}',
                                style: context.caption.tabular,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (extras.isNotEmpty) ...[
                const SizedBox(height: AppSpace.md),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: AppSpace.xxl,
                  runSpacing: AppSpace.md,
                  children: [
                    for (final (label, value) in extras)
                      Column(
                        children: [
                          Text(
                            value,
                            style: context.subtitle
                                .copyWith(fontWeight: FontWeight.w700)
                                .tabular,
                          ),
                          Text(label, style: context.caption),
                        ],
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpace.md),
        Row(
          children: [
            for (final (i, (label, count, color)) in counts.indexed) ...[
              if (i > 0) const SizedBox(width: AppSpace.sm),
              Expanded(
                child: AppCard(
                  radius: AppRadii.lg,
                  padding: const EdgeInsets.symmetric(vertical: AppSpace.md),
                  child: Column(
                    children: [
                      Text(
                        '$count',
                        style: context.title
                            .copyWith(
                              fontWeight: FontWeight.w700,
                              color: context.readable(color),
                            )
                            .tabular,
                      ),
                      Text(label, style: context.caption),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: AppSpace.xl),
        if (result.questionsAnalysis.isNotEmpty)
          Text(
            'Answers and explanations',
            style: context.subtitle.copyWith(fontWeight: FontWeight.w700),
          )
        else
          Text(
            'Question-wise answers are not available for this attempt.',
            textAlign: TextAlign.center,
            style: context.bodyMuted.copyWith(fontSize: 14),
          ),
      ],
    );
  }
}

class _QuestionCard extends StatelessWidget {
  final QuestionAnalysisModel qa;

  const _QuestionCard({required this.qa});

  @override
  Widget build(BuildContext context) {
    // Without the right option the question cannot be marked, so it is shown
    // as neither right nor wrong.
    final isScorable = qa.correctOptionIndex >= 0;
    final muted = context.palette.textSecondary;

    final (String status, Color tone) = !isScorable
        ? ('Not marked', muted)
        : !qa.isAttempted
            ? ('Skipped', muted)
            : qa.isCorrect
                ? ('Correct  +${_marks(qa.marksAwarded)}', AppColors.success)
                : ('Wrong  ${_marks(qa.marksAwarded)}', AppColors.error);

    return AppCard(
      padding: const EdgeInsets.all(AppSpace.lg),
      radius: AppRadii.lg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Q${qa.questionNumber}  •  ${qa.section}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.caption.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(width: AppSpace.sm),
              AppBadge(label: status, color: tone),
            ],
          ),
          if (qa.questionText.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpace.sm),
            Text(
              qa.questionText,
              style: context.body.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
          const SizedBox(height: AppSpace.md),
          for (final (i, text) in qa.optionTexts.indexed)
            _Option(
              letter: String.fromCharCode(65 + i),
              text: text,
              isRight: isScorable && qa.correctOptionIndex == i,
              isChosen: qa.selectedOptionIndex == i,
              isScorable: isScorable,
            ),
          if (!isScorable)
            Text(
              'The correct answer was not available, so this question could '
              'not be marked.',
              style: context.caption,
            ),
          if (qa.explanation.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpace.sm),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpace.md),
              decoration: BoxDecoration(
                color: context.palette.inputFill,
                borderRadius: AppRadii.smAll,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Explanation',
                    style: context.caption.copyWith(
                      fontWeight: FontWeight.w700,
                      color: context.palette.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSpace.xs),
                  Text(
                    qa.explanation,
                    style: context.label.copyWith(
                      fontWeight: FontWeight.w400,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Option extends StatelessWidget {
  final String letter;
  final String text;
  final bool isRight;
  final bool isChosen;
  final bool isScorable;

  const _Option({
    required this.letter,
    required this.text,
    required this.isRight,
    required this.isChosen,
    required this.isScorable,
  });

  @override
  Widget build(BuildContext context) {
    final (Color, IconData)? mark = isRight
        ? (AppColors.success, Icons.check_circle_rounded)
        : isChosen && isScorable
            ? (AppColors.error, Icons.cancel_rounded)
            : isChosen
                ? (context.colors.primary, Icons.radio_button_checked_rounded)
                : null;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpace.sm),
      padding: const EdgeInsets.all(AppSpace.md),
      decoration: BoxDecoration(
        color: mark?.$1.withValues(alpha: context.isDark ? 0.2 : 0.08),
        borderRadius: AppRadii.smAll,
        border: Border.all(color: mark?.$1 ?? context.palette.border),
      ),
      child: Row(
        children: [
          Text(
            letter,
            style: context.label.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Text(
              text,
              style: context.label.copyWith(fontWeight: FontWeight.w400),
            ),
          ),
          if (mark != null) Icon(mark.$2, color: context.readable(mark.$1), size: 18),
        ],
      ),
    );
  }
}

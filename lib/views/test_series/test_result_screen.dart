import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../models/test_attempt_model.dart';
import '../widgets/app_card.dart';
import '../widgets/stat_tile.dart';

class TestResultScreen extends StatelessWidget {
  final TestResultModel result;

  const TestResultScreen({super.key, required this.result});

  String _formatDuration(int seconds) {
    final int m = seconds ~/ 60;
    final int s = seconds % 60;
    return '${m}m ${s}s';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Performance Scorecard',
          style: context.subtitle.copyWith(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
      ),
      // A sliver list, not a scroll view wrapping a shrink-wrapped list.
      //
      // The analysis list is one card per question, and a shrink-wrapped list
      // builds every one of them the moment the scorecard opens - a hundred
      // cards, each with its own options and explanation box, for a full paper.
      // As slivers only the cards near the viewport are built. The padding and
      // the gaps are the same values as before: 16 around the page and 12
      // between the section title and the first card.
      body: CustomScrollView(
        // Keep roughly one card's worth built either side of the viewport.
        cacheExtent: 600,
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.pageGutter,
              AppSpace.pageGutter,
              AppSpace.pageGutter,
              AppSpace.md,
            ),
            sliver: SliverToBoxAdapter(
              child: _buildSummarySection(context),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.pageGutter,
              0,
              AppSpace.pageGutter,
              AppSpace.pageGutter,
            ),
            sliver: SliverList.separated(
              itemCount: result.questionsAnalysis.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpace.md),
              itemBuilder: (context, index) {
                final qa = result.questionsAnalysis[index];
                return _buildQuestionAnalysisCard(context, qa);
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Everything above the per-question list: the scorecard, the three counters
  /// and the section title.
  Widget _buildSummarySection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Score Summary Card
        Container(
          padding: const EdgeInsets.all(AppSpace.xl),
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: AppRadii.xlAll,
            boxShadow: AppShadows.glow(AppColors.primary),
          ),
          child: Column(
            children: [
              Text(
                result.testTitle,
                textAlign: TextAlign.center,
                style: context.subtitle.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: AppSpace.md),

              // Big Score
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    '${result.totalScore.toInt()}',
                    style: context.display
                        .copyWith(
                          fontSize: 48,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        )
                        .tabular,
                  ),
                  Text(
                    ' / ${result.maxMarks}',
                    style: context.title
                        .copyWith(
                          fontWeight: FontWeight.w600,
                          color: Colors.white70,
                        )
                        .tabular,
                  ),
                ],
              ),
              const SizedBox(height: AppSpace.lg),

              // Score metrics badges.
              //
              // Accuracy and time taken are worked out from this one attempt,
              // so the phone can show them. Rank and percentile cannot be:
              // they need every other student's score. When the server did not
              // send a rank the whole rank / percentile block is left out,
              // rather than printing "#0" and "0%" under the words
              // "All India Rank".
              //
              // TODO(backend): /result/submit_test must return a real `rank`,
              // `percentile` and `totalParticipants` computed across all
              // submissions for this test. Until it does, this block never
              // appears, and no "Rank N of M" line can be shown.
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: _buildSummaryMetric(
                        context, 'Accuracy', '${result.accuracyPercentage}%'),
                  ),
                  if (result.rank > 0) ...[
                    Expanded(
                      child: _buildSummaryMetric(
                          context, 'All India Rank', '#${result.rank}'),
                    ),
                    Expanded(
                      child: _buildSummaryMetric(
                          context, 'Percentile', '${result.percentile}%'),
                    ),
                  ],
                  Expanded(
                    child: _buildSummaryMetric(context, 'Time Taken',
                        _formatDuration(result.timeTakenSeconds)),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.xl),

        // Breakdown counters row
        Row(
          children: [
            Expanded(
              child: _buildCountCard(
                context,
                'Correct',
                '${result.correctCount}',
                AppColors.success,
                Icons.check_circle_rounded,
              ),
            ),
            const SizedBox(width: AppSpace.sm),
            Expanded(
              child: _buildCountCard(
                context,
                'Incorrect',
                '${result.incorrectCount}',
                AppColors.error,
                Icons.cancel_rounded,
              ),
            ),
            const SizedBox(width: AppSpace.sm),
            Expanded(
              child: _buildCountCard(
                context,
                'Unattempted',
                '${result.unattemptedCount}',
                context.palette.textSecondary,
                Icons.help_rounded,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpace.xl),

        // Question-by-Question Section. No heading over an empty list - say
        // plainly that the breakdown did not come back.
        if (result.questionsAnalysis.isNotEmpty)
          Text(
            'Detailed Question Analysis & Explanations',
            style: context.subtitle,
          )
        else
          Text(
            'A question-by-question breakdown was not available for this attempt.',
            style: context.bodyMuted,
          ),
      ],
    );
  }

  Widget _buildSummaryMetric(BuildContext context, String title, String value) {
    return Column(
      children: [
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.body
              .copyWith(fontWeight: FontWeight.bold, color: Colors.white)
              .tabular,
        ),
        const SizedBox(height: AppSpace.xxs),
        Text(
          title,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: context.caption.copyWith(color: Colors.white70),
        ),
      ],
    );
  }

  Widget _buildCountCard(
    BuildContext context,
    String label,
    String count,
    Color color,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: AppSpace.md,
        horizontal: AppSpace.sm,
      ),
      decoration: BoxDecoration(
        color: context.palette.card,
        borderRadius: AppRadii.lgAll,
        border: Border.all(color: color.withValues(alpha: 0.3)),
        boxShadow: AppShadows.card(context.isDark),
      ),
      child: StatTile(
        value: count,
        label: label,
        icon: icon,
        tone: color,
      ),
    );
  }

  Widget _buildQuestionAnalysisCard(
    BuildContext context,
    QuestionAnalysisModel qa,
  ) {
    // The server did not say which option is correct, so this question cannot
    // be marked at all. The scoring engine already counts it as unattempted;
    // here it must not be shown as wrong, and option A must not be dressed up
    // as the right answer.
    final bool isScorable = qa.correctOptionIndex >= 0;

    Color statusColor;
    String statusLabel;

    if (!isScorable) {
      statusColor = context.palette.textSecondary;
      statusLabel = 'Not scored';
    } else if (!qa.isAttempted) {
      statusColor = context.palette.textSecondary;
      statusLabel = 'Unattempted (0 Marks)';
    } else if (qa.isCorrect) {
      statusColor = AppColors.success;
      statusLabel = 'Correct (+${qa.marksAwarded.toInt()} Marks)';
    } else {
      statusColor = AppColors.error;
      statusLabel = 'Incorrect (${qa.marksAwarded.toInt()} Marks)';
    }

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Q${qa.questionNumber} • ${qa.section}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.label.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: AppSpace.sm),
              AppBadge(label: statusLabel, color: statusColor),
            ],
          ),
          const SizedBox(height: AppSpace.sm),

          // Question Text - nothing when the server did not send it.
          if (qa.questionText.trim().isNotEmpty)
            Text(
              qa.questionText,
              style: context.label.copyWith(
                fontWeight: FontWeight.w400,
                height: 1.4,
              ),
            ),
          const SizedBox(height: AppSpace.md),

          // Options summary
          Column(
            children: List.generate(qa.optionTexts.length, (optIdx) {
              final isSelected = qa.selectedOptionIndex == optIdx;
              // Never true on an unscorable question, so no option is painted
              // green and no option is painted red.
              final isCorrectOption =
                  isScorable && qa.correctOptionIndex == optIdx;

              Color? optBg;
              Color optBorder = context.palette.border;

              if (isCorrectOption) {
                optBg = AppColors.successLight;
                optBorder = AppColors.success;
              } else if (isSelected && !isScorable) {
                // The student's own choice, marked neither right nor wrong.
                optBg = context.palette.primarySoft;
                optBorder = context.colors.primary;
              } else if (isSelected && !qa.isCorrect) {
                optBg = AppColors.errorLight;
                optBorder = AppColors.error;
              }

              return Container(
                margin: const EdgeInsets.only(bottom: AppSpace.xs),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.md,
                  vertical: AppSpace.sm,
                ),
                decoration: BoxDecoration(
                  color: optBg,
                  borderRadius: AppRadii.smAll,
                  border: Border.all(color: optBorder),
                ),
                child: Row(
                  children: [
                    Text(
                      String.fromCharCode(65 + optIdx),
                      style: context.caption
                          .copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: AppSpace.sm),
                    Expanded(
                      child: Text(
                        qa.optionTexts[optIdx],
                        style:
                            context.label.copyWith(fontWeight: FontWeight.w400),
                      ),
                    ),
                    if (isCorrectOption)
                      const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 16)
                    else if (isSelected && !isScorable)
                      Icon(Icons.radio_button_checked_rounded,
                          color: context.colors.primary, size: 16)
                    else if (isSelected && !qa.isCorrect)
                      const Icon(Icons.cancel_rounded, color: AppColors.error, size: 16),
                  ],
                ),
              );
            }),
          ),

          // One plain line saying why this question has no result.
          if (!isScorable) ...[
            const SizedBox(height: AppSpace.xs),
            Text(
              'The correct answer was not available, so this question could not be marked.',
              style: context.caption.copyWith(
                color: context.palette.textSecondary,
              ),
            ),
          ],
          const SizedBox(height: AppSpace.sm),

          // Explanation box - only when there is an explanation to put in it,
          // rather than a heading over a blank panel.
          if (qa.explanation.trim().isNotEmpty)
            Container(
            padding: const EdgeInsets.all(AppSpace.md),
            decoration: BoxDecoration(
              color: context.isDark
                  ? Colors.white10
                  : const Color(0xFFFFFBEB),
              borderRadius: AppRadii.smAll,
              border: Border.all(color: const Color(0xFFFDE68A)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.lightbulb_outline_rounded,
                        size: 16, color: Colors.amber.shade800),
                    const SizedBox(width: AppSpace.xs),
                    Expanded(
                      child: Text(
                        'Explanation & Concept Solution:',
                        style: context.caption.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.amber.shade900,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.xs),
                Text(
                  qa.explanation,
                  style: context.caption.copyWith(
                    color: context.palette.textPrimary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

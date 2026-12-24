import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/test_series_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/app_navigator.dart';
import '../../models/test_attempt_model.dart';
import '../../models/test_series_model.dart';
import '../test_series/test_detail_screen.dart';
import '../test_series/test_result_screen.dart';
import 'app_card.dart';

/// "135 questions · 60 min · 540 marks", from the figures that are known.
String testFacts(TestSeriesModel test) => [
      if (test.totalQuestions > 0) '${test.totalQuestions} questions',
      if (test.durationMinutes > 0) '${test.durationMinutes} min',
      if (test.totalMarks > 0) '${test.totalMarks} marks',
    ].join('  •  ');

String scoreText(TestResultModel a) {
  final s = a.totalScore;
  final score = s == s.roundToDouble() ? '${s.toInt()}' : s.toStringAsFixed(1);
  return '$score / ${a.maxMarks}';
}

/// The one test card, used on Home and on the Tests tab.
class TestCard extends StatelessWidget {
  final TestSeriesModel test;

  const TestCard({super.key, required this.test});

  static const _badgeColor = Color(0xFFD97706);

  @override
  Widget build(BuildContext context) {
    final attempt = context.select<TestSeriesController, TestResultModel?>(
      (c) => c.attemptFor(test.id),
    );

    return AppCard(
      padding: const EdgeInsets.all(AppSpace.md),
      radius: AppRadii.lg,
      onTap: () => AppNavigator.push(
        context,
        TestDetailScreen(testSeriesId: test.id),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              borderRadius: AppRadii.mdAll,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.lerp(_badgeColor, Colors.white, 0.22)!,
                  _badgeColor,
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: _badgeColor.withValues(alpha: 0.30),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: const Icon(
              Icons.assignment_rounded,
              size: 20,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  test.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.label.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpace.xxs),
                Text(testFacts(test), style: context.caption.tabular),
                if (attempt != null) ...[
                  const SizedBox(height: AppSpace.xs),
                  AppBadge(
                    label: 'Your score ${scoreText(attempt)}',
                    color: AppColors.success,
                    icon: Icons.check_rounded,
                  ),
                ] else if (!test.canAccess) ...[
                  const SizedBox(height: AppSpace.xs),
                  AppBadge(
                    label: '₹${test.price.toInt()}',
                    icon: Icons.lock_rounded,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpace.xs),
          Icon(
            Icons.chevron_right_rounded,
            size: 20,
            color: context.palette.textSecondary,
          ),
        ],
      ),
    );
  }
}

/// A test already taken, opening its result.
class AttemptCard extends StatelessWidget {
  final TestResultModel attempt;

  const AttemptCard({super.key, required this.attempt});

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  @override
  Widget build(BuildContext context) {
    final percent = attempt.accuracyPercentage.clamp(0, 100).toDouble();
    final d = attempt.submittedAt;
    return AppCard(
      padding: const EdgeInsets.all(AppSpace.md),
      radius: AppRadii.lg,
      onTap: () => AppNavigator.push(
        context,
        TestResultScreen(result: attempt),
      ),
      child: Row(
        children: [
          SizedBox.square(
            dimension: 40,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: percent / 100,
                  strokeWidth: 3.5,
                  strokeCap: StrokeCap.round,
                ),
                Center(
                  child: Text(
                    '${percent.round()}%',
                    style: context.caption
                        .copyWith(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: context.palette.textPrimary,
                        )
                        .tabular,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  attempt.testTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.label.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: AppSpace.xxs),
                Text(
                  '${scoreText(attempt)} marks  •  '
                  '${d.day} ${_months[d.month - 1]} ${d.year}',
                  style: context.caption.tabular,
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            size: 20,
            color: context.palette.textSecondary,
          ),
        ],
      ),
    );
  }
}

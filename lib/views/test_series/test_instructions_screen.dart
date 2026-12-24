import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/test_series_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/app_navigator.dart';
import '../../models/test_attempt_model.dart';
import '../../models/test_series_model.dart';
import '../widgets/app_card.dart';
import '../widgets/custom_button.dart';
import '../widgets/test_card.dart';
import 'test_attempt_screen.dart';
import 'test_detail_screen.dart';

/// Everything about one paper, and the button that starts it.
class TestInstructionsScreen extends StatefulWidget {
  final TestItemModel test;

  /// The series it belongs to, for the category and the description.
  final TestSeriesModel? series;

  const TestInstructionsScreen({super.key, required this.test, this.series});

  @override
  State<TestInstructionsScreen> createState() => _TestInstructionsScreenState();
}

class _TestInstructionsScreenState extends State<TestInstructionsScreen> {
  bool _starting = false;

  Future<void> _start() async {
    final controller = context.read<TestSeriesController>();
    setState(() => _starting = true);
    final started = await controller.startExam(widget.test);
    if (!mounted) return;
    // Stay here when the paper did not load or is empty, rather than opening
    // an exam with no questions in it.
    if (!started) {
      setState(() => _starting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            controller.errorMessage ??
                'This test could not be loaded. Please try again.',
          ),
        ),
      );
      return;
    }
    AppNavigator.pushReplacement(context, const TestAttemptScreen());
  }

  @override
  Widget build(BuildContext context) {
    final test = widget.test;
    final canTake = test.isFree || (widget.series?.canAccess ?? true);
    final attempt = context.select<TestSeriesController, TestResultModel?>(
      (c) => c.attemptFor(test.id),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Test details')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpace.lg),
        children: [
          TestHeading(
            series: widget.series,
            title: test.title.trim().isEmpty
                ? widget.series?.title ?? ''
                : test.title,
          ),
          const SizedBox(height: AppSpace.lg),
          _Facts(test: test),
          if (attempt != null) ...[
            const SizedBox(height: AppSpace.xl),
            _heading(context, 'Your last attempt'),
            AttemptCard(attempt: attempt),
          ],
          const SizedBox(height: AppSpace.xl),
          _heading(context, 'Before you start'),
          AppCard(
            padding: const EdgeInsets.all(AppSpace.lg),
            radius: AppRadii.lg,
            child: Column(
              children: [
                if (test.durationMinutes > 0)
                  const _Rule(
                    icon: Icons.timer_outlined,
                    text: 'The clock starts as soon as you begin, and keeps '
                        'running even if you leave the app. When time is up '
                        'your answers are submitted.',
                  ),
                if (test.negativeMarking > 0)
                  _Rule(
                    icon: Icons.remove_circle_outline_rounded,
                    text: 'A wrong answer loses ${test.negativeMarking} marks. '
                        'A question left blank loses nothing.',
                  ),
                if (test.passingMarks > 0)
                  _Rule(
                    icon: Icons.flag_outlined,
                    text: 'You need ${test.passingMarks} marks to pass.',
                  ),
                // The server clears the old marks when a test is started again.
                if (attempt != null)
                  const _Rule(
                    icon: Icons.replay_rounded,
                    text: 'Taking the test again replaces your last score.',
                  ),
                const _Rule(
                  icon: Icons.bookmark_border_rounded,
                  text: 'You can change an answer, or mark a question and come '
                      'back to it, until you submit.',
                ),
                const _Rule(
                  icon: Icons.wifi_rounded,
                  text: 'Do not close the app before you submit, and stay '
                      'online. Unsubmitted answers are not saved.',
                  isLast: true,
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: context.palette.surface,
          border: Border(top: BorderSide(color: context.palette.border)),
        ),
        child: SafeArea(
          minimum: const EdgeInsets.all(AppSpace.md),
          child: CustomButton(
            text: !canTake
                ? 'Not unlocked yet'
                : attempt == null
                    ? 'Start test'
                    : 'Take the test again',
            isLoading: _starting,
            onPressed: canTake ? _start : null,
            height: AppSizes.button,
          ),
        ),
      ),
    );
  }

  Widget _heading(BuildContext context, String text) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpace.md),
        child: Text(
          text,
          style: context.subtitle.copyWith(fontWeight: FontWeight.w700),
        ),
      );
}

/// Questions, minutes and marks. A 0 means the server did not say, so that
/// figure is left out.
class _Facts extends StatelessWidget {
  final TestItemModel test;

  const _Facts({required this.test});

  @override
  Widget build(BuildContext context) {
    final facts = [
      if (test.totalQuestions > 0)
        (Icons.help_outline_rounded, '${test.totalQuestions}', 'Questions'),
      if (test.durationMinutes > 0)
        (Icons.timer_outlined, '${test.durationMinutes}', 'Minutes'),
      if (test.totalMarks > 0)
        (Icons.star_outline_rounded, '${test.totalMarks}', 'Marks'),
    ];
    if (facts.isEmpty) return const SizedBox.shrink();

    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.lg),
      radius: AppRadii.lg,
      child: Row(
        children: [
          for (final (icon, value, label) in facts)
            Expanded(
              child: Column(
                children: [
                  Icon(icon, size: 20, color: context.colors.primary),
                  const SizedBox(height: AppSpace.xs),
                  Text(
                    value,
                    style: context.title
                        .copyWith(fontWeight: FontWeight.w700)
                        .tabular,
                  ),
                  Text(label, style: context.caption),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Rule extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool isLast;

  const _Rule({required this.icon, required this.text, this.isLast = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : AppSpace.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.primary),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Text(
              text,
              style: context.label.copyWith(
                fontWeight: FontWeight.w400,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

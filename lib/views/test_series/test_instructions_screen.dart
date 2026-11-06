import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/test_series_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/app_navigator.dart';
import '../../models/test_series_model.dart';
import 'test_attempt_screen.dart';

class TestInstructionsScreen extends StatefulWidget {
  final TestItemModel test;

  const TestInstructionsScreen({
    super.key,
    required this.test,
  });

  @override
  State<TestInstructionsScreen> createState() => _TestInstructionsScreenState();
}

class _TestInstructionsScreenState extends State<TestInstructionsScreen> {
  bool _agreedToRules = false;

  @override
  Widget build(BuildContext context) {
    final test = widget.test;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Examination Instructions',
          style: context.subtitle.copyWith(fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => AppNavigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpace.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpace.xl),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: context.isDark
                        ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
                        : [AppColors.primary, const Color(0xFF1D4ED8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: AppRadii.xlAll,
                  boxShadow: AppShadows.raised(context.isDark),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ROOTS ALL-INDIA TEST SERIES',
                      style: context.caption.copyWith(
                        color: const Color(0xFF93C5FD),
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.1,
                      ),
                    ),
                    const SizedBox(height: AppSpace.xs),
                    Text(
                      test.title,
                      style: context.title.copyWith(color: Colors.white),
                    ),
                    const SizedBox(height: AppSpace.lg),
                    Wrap(
                      spacing: AppSpace.sm,
                      runSpacing: AppSpace.sm,
                      children: [
                        _buildStatChip(Icons.access_time_rounded, '${test.durationMinutes} Mins'),
                        _buildStatChip(Icons.help_outline_rounded, '${test.totalQuestions} Questions'),
                        _buildStatChip(Icons.star_rounded, '${test.totalMarks} Marks'),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpace.xl),

              Text('Marking Scheme & Pattern', style: context.subtitle),
              const SizedBox(height: AppSpace.sm),
              Container(
                padding: const EdgeInsets.all(AppSpace.lg),
                decoration: BoxDecoration(
                  color: context.palette.inputFill,
                  borderRadius: AppRadii.lgAll,
                  border: Border.all(color: context.palette.border),
                ),
                child: Column(
                  children: [
                    _buildRow('Correct Answer', '+4.00 Marks', AppColors.success),
                    const Divider(height: AppSpace.lg),
                    _buildRow('Wrong / Incorrect Answer', '-${test.negativeMarking} Marks', AppColors.error),
                    const Divider(height: AppSpace.lg),
                    _buildRow('Unattempted Question', '0.00 Marks',
                        context.palette.textSecondary),
                    const Divider(height: AppSpace.lg),
                    _buildRow('Passing Criterion', '${test.passingMarks} Marks', AppColors.primary),
                  ],
                ),
              ),
              const SizedBox(height: AppSpace.xl),

              Text('Important Examination Rules', style: context.subtitle),
              const SizedBox(height: AppSpace.sm),
              _buildRule(1, 'Timer will start immediately once you press Begin Examination. The clock does not pause.'),
              _buildRule(2, 'Do NOT switch tabs or minimize the app. Doing so may trigger auto-submission.'),
              _buildRule(3, 'You can mark questions for review and navigate between questions using the Question Palette.'),
              _buildRule(4, 'Your responses are saved in real-time. Click Submit Test Paper only when you have completed all sections.'),
              const SizedBox(height: AppSpace.xl),

              // Agreement Checkbox
              InkWell(
                onTap: () => setState(() => _agreedToRules = !_agreedToRules),
                borderRadius: AppRadii.mdAll,
                child: Container(
                  padding: const EdgeInsets.all(AppSpace.md),
                  decoration: BoxDecoration(
                    color: _agreedToRules
                        ? AppColors.primary.withValues(alpha: 0.08)
                        : context.palette.card,
                    borderRadius: AppRadii.mdAll,
                    border: Border.all(
                      color: _agreedToRules
                          ? AppColors.primary
                          : context.palette.border,
                    ),
                  ),
                  child: Row(
                    children: [
                      Checkbox(
                        value: _agreedToRules,
                        activeColor: AppColors.primary,
                        onChanged: (v) => setState(() => _agreedToRules = v ?? false),
                      ),
                      const SizedBox(width: AppSpace.sm),
                      Expanded(
                        child: Text(
                          'I have read all examination rules and agree to take the test in strict test environment.',
                          style: context.label
                              .copyWith(fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpace.xxl),

              // Begin Examination Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: AppRadii.lgAll),
                  ),
                  onPressed: _agreedToRules
                      ? () async {
                          final controller = context.read<TestSeriesController>();
                          final started = await controller.startExam(widget.test);
                          if (!context.mounted) return;
                          // The paper failed to load. Stay here rather than
                          // pushing the student onto an exam screen that has
                          // no questions and no way back.
                          if (!started) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  controller.errorMessage ??
                                      'Could not load this test paper. Please check your connection and try again.',
                                ),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                            return;
                          }
                          AppNavigator.pushReplacement(
                            context,
                            const TestAttemptScreen(),
                          );
                        }
                      : null,
                  child: Text(
                    'Begin Examination Now →',
                    style: context.label.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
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

  Widget _buildStatChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.sm,
        vertical: AppSpace.xs,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: AppRadii.smAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 14),
          const SizedBox(width: AppSpace.xs),
          Text(
            label,
            style: context.caption
                .copyWith(color: Colors.white, fontWeight: FontWeight.w600)
                .tabular,
          ),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value, Color valColor) {
    return Row(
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
              .copyWith(fontWeight: FontWeight.bold, color: valColor)
              .tabular,
        ),
      ],
    );
  }

  Widget _buildRule(int number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$number',
                style: context.caption
                    .copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    )
                    .tabular,
              ),
            ),
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Text(
              text,
              style: context.label.copyWith(
                fontWeight: FontWeight.w400,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/app_navigator.dart';
import '../counseling/academic_counseling_screen.dart';
import '../widgets/app_card.dart';

class AboutUsScreen extends StatelessWidget {
  const AboutUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final accent = context.colors.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text('About Roots Classes'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => AppNavigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await Future.delayed(const Duration(milliseconds: 350));
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSpace.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hero Banner
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpace.md),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0F172A), Color(0xFF1E3A8A)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: AppRadii.mdAll,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: AppRadii.smAll,
                        ),
                        child: Text(
                          'ESTABLISHED IN LUDHIANA',
                          style: context.caption.copyWith(
                            fontSize: 9.5,
                            color: const Color(0xFF93C5FD),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpace.sm),
                      Text(
                        'Rooting Strong Foundations, Nurturing National Ranks',
                        style: context.subtitle.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Roots Classes is Punjab’s premier institute preparing students for JEE Main & Advanced, NEET UG, CBSE Board Boosters, and Junior Science Olympiads.',
                        style: context.caption.copyWith(
                          color: Colors.white.withValues(alpha: 0.85),
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpace.md),

                // Director's Desk
                Text("From the Director's Desk", style: context.label.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: AppSpace.xs),
                AppCard(
                  padding: const EdgeInsets.all(AppSpace.md),
                  radius: AppRadii.md,
                  color: context.palette.inputFill,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '“At Roots Classes, we believe that competitive exam excellence is not a matter of luck — it is the science of conceptual mastery, systematic practice, and unyielding discipline.”',
                        style: context.caption.copyWith(
                          color: context.palette.textSecondary,
                          fontStyle: FontStyle.italic,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: AppSpace.sm),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Akash Deep',
                                style: context.label.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                'Founder & Academic Director • Roots Classes',
                                style: context.caption.copyWith(fontSize: 10.5),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.verified_rounded, color: accent, size: 18),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpace.md),

                Text('Key Pillars of Success', style: context.label.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: AppSpace.xs),
                _buildPillarTile(context, Icons.psychology_rounded, 'First-Principles Pedagogy', 'We eliminate rote learning. Every law and formula is derived from scratch to build intuition.'),
                const SizedBox(height: AppSpace.sm),
                _buildPillarTile(context, Icons.analytics_rounded, 'AI-Driven Test Series & AIR Predictor', 'Weekly simulated mock exams with percentile reports, accuracy metrics, and weak-area diagnosis.'),
                const SizedBox(height: AppSpace.sm),
                _buildPillarTile(context, Icons.groups_rounded, 'Small Batch Sizes (Max 30 Students)', 'Ensures personal attention for every single student. No crowded halls with anonymous faces.'),
                const SizedBox(height: AppSpace.md),

                SizedBox(
                  width: double.infinity,
                  height: 42,
                  child: ElevatedButton(
                    onPressed: () {
                      AppNavigator.push(context, const AcademicCounselingScreen());
                    },
                    child: const Text('Book a Free Campus Visit / Counseling'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPillarTile(
    BuildContext context,
    IconData icon,
    String title,
    String desc,
  ) {
    final accent = context.colors.primary;

    return AppCard(
      padding: const EdgeInsets.all(AppSpace.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: AppRadii.smAll,
            ),
            child: Icon(icon, color: accent, size: 18),
          ),
          const SizedBox(width: AppSpace.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: context.label.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  desc,
                  style: context.caption.copyWith(
                    fontSize: 11.5,
                    height: 1.3,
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

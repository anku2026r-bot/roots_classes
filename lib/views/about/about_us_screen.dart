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
        actions: [
          IconButton(
            tooltip: 'Refresh Institute Profile',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () async {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Refreshing institute information...'), duration: Duration(milliseconds: 600)),
              );
              await Future.delayed(const Duration(milliseconds: 350));
            },
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await Future.delayed(const Duration(milliseconds: 350));
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSpace.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hero Banner
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpace.xl),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0F172A), Color(0xFF1E3A8A)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: AppRadii.xlAll,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpace.sm,
                          vertical: AppSpace.xs,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: AppRadii.smAll,
                        ),
                        child: Text(
                          'ESTABLISHED IN LUDHIANA',
                          style: context.caption.copyWith(
                            color: const Color(0xFF93C5FD),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpace.md),
                      Text(
                        'Rooting Strong Foundations, Nurturing National Ranks',
                        style: context.title.copyWith(color: Colors.white),
                      ),
                      const SizedBox(height: AppSpace.sm),
                      Text(
                        'Roots Classes is Punjab’s premier institute preparing students for JEE Main & Advanced, NEET UG, CBSE Board Boosters, and Junior Science Olympiads.',
                        style: context.label.copyWith(
                          fontWeight: FontWeight.w400,
                          color: Colors.white.withValues(alpha: 0.85),
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpace.xl),

                // Director's Desk
                Text("From the Director's Desk", style: context.subtitle),
                const SizedBox(height: AppSpace.md),
                AppCard(
                  padding: const EdgeInsets.all(AppSpace.lg),
                  radius: AppRadii.xl,
                  color: context.palette.inputFill,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '“At Roots Classes, we believe that competitive exam excellence is not a matter of luck — it is the science of conceptual mastery, systematic practice, and unyielding discipline.”',
                        style: context.bodyMuted.copyWith(
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      const SizedBox(height: AppSpace.md),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Akash Deep',
                                style: context.body.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                'Founder & Academic Director • Roots Classes',
                                style: context.caption,
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.all(AppSpace.sm),
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.verified_rounded, color: accent, size: 22),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpace.xl),

                Text('Key Pillars of Success', style: context.subtitle),
                const SizedBox(height: AppSpace.md),
                _buildPillarTile(context, Icons.psychology_rounded, 'First-Principles Pedagogy', 'We eliminate rote learning. Every law and formula is derived from scratch to build intuition.'),
                const SizedBox(height: AppSpace.md),
                _buildPillarTile(context, Icons.analytics_rounded, 'AI-Driven Test Series & AIR Predictor', 'Weekly simulated mock exams with percentile reports, accuracy metrics, and weak-area diagnosis.'),
                const SizedBox(height: AppSpace.md),
                _buildPillarTile(context, Icons.groups_rounded, 'Small Batch Sizes (Max 30 Students)', 'Ensures personal attention for every single student. No crowded halls with anonymous faces.'),
                const SizedBox(height: AppSpace.xl),

                SizedBox(
                  width: double.infinity,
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
      padding: const EdgeInsets.all(AppSpace.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpace.sm),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: AppRadii.mdAll,
            ),
            child: Icon(icon, color: accent, size: 22),
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: context.label.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpace.xs),
                Text(
                  desc,
                  style: context.caption.copyWith(
                    fontSize: 12.5,
                    height: 1.35,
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

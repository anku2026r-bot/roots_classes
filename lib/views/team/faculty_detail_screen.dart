import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/app_navigator.dart';
import '../../models/team_member_model.dart';
import '../counseling/academic_counseling_screen.dart';
import '../widgets/app_card.dart';

class FacultyDetailScreen extends StatelessWidget {
  final TeamMemberModel member;

  const FacultyDetailScreen({
    super.key,
    required this.member,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final accent = context.colors.primary;

    return Scaffold(
      appBar: AppBar(
        title: Text(member.name),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => AppNavigator.pop(context),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh Faculty Profile',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () async {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Refreshing faculty profile...'), duration: Duration(milliseconds: 600)),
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
                // Faculty Header Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpace.xl),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: context.isDark
                          ? [palette.card, palette.background]
                          : const [AppColors.primary, Color(0xFF1D4ED8)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: AppRadii.xlAll,
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundColor: Colors.white24,
                        backgroundImage: member.avatarUrl != null && member.avatarUrl!.isNotEmpty
                            ? NetworkImage(member.avatarUrl!)
                            : null,
                        child: member.avatarUrl == null || member.avatarUrl!.isEmpty
                            ? Text(
                                member.name.isNotEmpty ? member.name[0] : 'F',
                                style: context.display.copyWith(
                                  color: Colors.white,
                                ),
                              )
                            : null,
                      ),
                      const SizedBox(width: AppSpace.lg),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpace.sm,
                                vertical: AppSpace.xxs,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: AppRadii.smAll,
                              ),
                              child: Text(
                                member.subject.toUpperCase(),
                                style: context.caption.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.1,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpace.xs),
                            Text(
                              member.name,
                              style: context.title.copyWith(color: Colors.white),
                            ),
                            const SizedBox(height: AppSpace.xs),
                            Text(
                              member.experience,
                              style: context.label.copyWith(
                                fontWeight: FontWeight.w400,
                                color: Colors.white.withValues(alpha: 0.85),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpace.xl),

                Text('Academic Credentials & Role', style: context.subtitle),
                const SizedBox(height: AppSpace.md),
                AppCard(
                  color: palette.inputFill,
                  child: Column(
                    children: [
                      _buildDetailRow(context, 'Designation', member.designation),
                      const Divider(height: AppSpace.lg),
                      _buildDetailRow(context, 'Subject Domain', member.subject),
                      const Divider(height: AppSpace.lg),
                      _buildDetailRow(context, 'Teaching Experience', member.experience),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpace.xl),

                Text('About Mentor', style: context.subtitle),
                const SizedBox(height: AppSpace.md),
                Text(
                  member.bio.isNotEmpty
                      ? member.bio
                      : 'Senior academic faculty at Roots Classes dedicated to conceptual clarity, rigorous derivation mastery, and individual student problem-solving pedagogy.',
                  style: context.bodyMuted,
                ),
                const SizedBox(height: AppSpace.xl),

                // Mentorship CTA
                Container(
                  padding: const EdgeInsets.all(AppSpace.lg),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.08),
                    borderRadius: AppRadii.xlAll,
                    border: Border.all(color: accent.withValues(alpha: 0.2)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.school_rounded, color: accent),
                          const SizedBox(width: AppSpace.sm),
                          Text('Want 1-on-1 Guidance?', style: context.subtitle),
                        ],
                      ),
                      const SizedBox(height: AppSpace.xs),
                      Text(
                        'Book a personalized doubt clearance and study roadmap session with ${member.name}.',
                        style: context.label.copyWith(
                          fontWeight: FontWeight.w400,
                          color: palette.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpace.lg),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            AppNavigator.push(
                              context,
                              AcademicCounselingScreen(initialStream: member.subject),
                            );
                          },
                          child: const Text('Schedule Mentorship Session'),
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
    );
  }

  Widget _buildDetailRow(BuildContext context, String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: context.label.copyWith(
            fontWeight: FontWeight.w400,
            color: context.palette.textSecondary,
          ),
        ),
        Text(
          value,
          style: context.label.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

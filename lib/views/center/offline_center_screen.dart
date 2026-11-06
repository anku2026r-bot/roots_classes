import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/app_navigator.dart';
import '../widgets/app_card.dart';

class OfflineCenterScreen extends StatelessWidget {
  const OfflineCenterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Roots Offline Centers & Help'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => AppNavigator.pop(context),
        ),
      ),
      body: SafeArea(
        // The centre's address and facilities are fixed content, so there was
        // nothing for the old refresh button or pull-to-refresh to fetch -
        // both just waited 350ms and showed "Refreshing campus details...".
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppSpace.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hero Campus Card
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
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(AppSpace.sm),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.location_on_rounded,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: AppSpace.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'LUDHIANA FLAGSHIP CENTER',
                                style: context.caption.copyWith(
                                  color: const Color(0xFF93C5FD),
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.1,
                                ),
                              ),
                              Text(
                                'Roots Classes Official Campus',
                                style: context.subtitle.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpace.lg),
                    Text(
                      'Gill Rd, Opp. ITI College, Shilapuri, Ludhiana, Punjab 141003',
                      style: context.body.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: AppSpace.lg),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.md,
                        vertical: AppSpace.sm,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: AppRadii.smAll,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.access_time_filled_rounded,
                            color: Colors.amber,
                            size: 16,
                          ),
                          const SizedBox(width: AppSpace.sm),
                          Flexible(
                            child: Text(
                              'Center Timings: Mon - Sat: 9:00 AM - 7:00 PM',
                              style: context.caption
                                  .copyWith(fontSize: 12.5, color: Colors.white)
                                  .tabular,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpace.xl),

              Text(
                'Direct Contact & Counselor Helpline',
                style: context.subtitle,
              ),
              const SizedBox(height: AppSpace.md),

              // Helpline Card 1
              _buildContactCard(
                context,
                icon: Icons.phone_in_talk_rounded,
                color: const Color(0xFF10B981),
                title: 'Official Academic Helpline',
                subtitle: '+91 98775-15330',
                // The app has no url_launcher, so it cannot open the
                // dialler. It used to say "Dialing Roots Classes..." and do
                // nothing. Copying the number is something it can really do.
                actionLabel: 'Copy Number',
                onAction: () async {
                  await Clipboard.setData(
                    const ClipboardData(text: '+91 98775-15330'),
                  );
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Phone number copied. Paste it into your phone or WhatsApp to get in touch.',
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: AppSpace.md),

              // Email Card
              _buildContactCard(
                context,
                icon: Icons.email_rounded,
                color: const Color(0xFF2563EB),
                title: 'Admissions & Student Queries',
                subtitle: 'rootsclasses1313@gmail.com',
                actionLabel: 'Copy Email',
                onAction: () async {
                  await Clipboard.setData(
                    const ClipboardData(text: 'rootsclasses1313@gmail.com'),
                  );
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Email address copied. Paste it into your mail app to write to us.',
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: AppSpace.xl),

              Text(
                'Campus Facilities & Infrastructure',
                style: context.subtitle,
              ),
              const SizedBox(height: AppSpace.md),

              _buildFacilityTile(
                context,
                Icons.air_rounded,
                'Smart Tech Classrooms',
                'Fully air-conditioned lecture theatres equipped with 4K interactive digital teaching displays.',
              ),
              const SizedBox(height: AppSpace.md),
              _buildFacilityTile(
                context,
                Icons.local_library_rounded,
                'Self-Study Library & Reading Pods',
                'Quiet, distraction-free library open 7 days a week with 2000+ reference volumes and study spaces.',
              ),
              const SizedBox(height: AppSpace.md),
              _buildFacilityTile(
                context,
                Icons.support_agent_rounded,
                'Daily Doubt Clearance Counters',
                'Dedicated faculty available after every lecture from 4:00 PM to 7:00 PM for 1-on-1 query resolution.',
              ),
              const SizedBox(height: AppSpace.md),
              _buildFacilityTile(
                context,
                Icons.fingerprint_rounded,
                'Biometric Safety & Parent SMS Alerts',
                'Instant entry & exit SMS updates sent to parents along with automated weekly attendance logs.',
              ),
              const SizedBox(height: AppSpace.xl),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContactCard(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required String actionLabel,
    required VoidCallback onAction,
  }) {
    return AppCard(
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpace.md),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.caption.copyWith(fontSize: 12)),
                const SizedBox(height: AppSpace.xxs),
                Text(
                  subtitle,
                  // A phone number and an address: figures that line up.
                  style: context.body
                      .copyWith(fontWeight: FontWeight.w700)
                      .tabular,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpace.sm),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: color,
              minimumSize: const Size(0, 40),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.md,
                vertical: AppSpace.sm,
              ),
            ),
            onPressed: onAction,
            child: Text(
              actionLabel,
              style: context.caption.copyWith(
                fontSize: 12,
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFacilityTile(
    BuildContext context,
    IconData icon,
    String title,
    String desc,
  ) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpace.md),
      radius: AppRadii.md,
      color: context.palette.inputFill,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: context.colors.primary, size: 22),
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
                const SizedBox(height: AppSpace.xxs),
                Text(
                  desc,
                  style: context.caption.copyWith(fontSize: 12.5, height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

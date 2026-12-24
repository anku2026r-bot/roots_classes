import 'package:flutter/material.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/app_navigator.dart';
import '../widgets/app_card.dart';
import '../widgets/contact_card.dart';

class OfflineCenterScreen extends StatelessWidget {
  const OfflineCenterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ludhiana centre'),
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
          padding: const EdgeInsets.all(AppSpace.lg),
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
                                'LUDHIANA',
                                style: context.caption.copyWith(
                                  color: const Color(0xFF93C5FD),
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.1,
                                ),
                              ),
                              Text(
                                'Roots Classes centre',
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
                              'Mon to Sat, 9:00 AM – 7:00 PM',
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

              const ContactCard(showDirections: true),
              const SizedBox(height: AppSpace.xl),

              Text(
                'At the centre',
                style: context.subtitle.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: AppSpace.md),

              _buildFacilityTile(
                context,
                Icons.air_rounded,
                'Digital classrooms',
                'Fully air-conditioned lecture theatres equipped with 4K interactive digital teaching displays.',
              ),
              const SizedBox(height: AppSpace.md),
              _buildFacilityTile(
                context,
                Icons.local_library_rounded,
                'Library and self-study',
                'Quiet, distraction-free library open 7 days a week with 2000+ reference volumes and study spaces.',
              ),
              const SizedBox(height: AppSpace.md),
              _buildFacilityTile(
                context,
                Icons.support_agent_rounded,
                'Daily doubt sessions',
                'Dedicated faculty available after every lecture from 4:00 PM to 7:00 PM for 1-on-1 query resolution.',
              ),
              const SizedBox(height: AppSpace.md),
              _buildFacilityTile(
                context,
                Icons.fingerprint_rounded,
                'SMS updates for parents',
                'Instant entry & exit SMS updates sent to parents along with automated weekly attendance logs.',
              ),
              const SizedBox(height: AppSpace.xl),
            ],
          ),
        ),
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
      radius: AppRadii.lg,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppIconTile(icon: icon, color: context.colors.primary),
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

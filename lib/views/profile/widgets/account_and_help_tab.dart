import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../widgets/custom_button.dart';
import '../../legal/privacy_policy_screen.dart';
import '../../legal/terms_conditions_screen.dart';
import '../../center/offline_center_screen.dart';
import '../../../core/utils/app_navigator.dart';
import 'profile_tiles.dart';

/// Tab 3 of the profile: personal details, preferences, security, support
/// and sign out.
///
/// Every personal detail below is nullable. A detail the account does not
/// carry has its whole row left out - the rows used to be filled with
/// stand-ins ('Model Town, Ludhiana, Punjab', '15-04-2006', 'Male') that read
/// exactly like real answers.
class AccountAndHelpTab extends StatelessWidget {
  final String? userPhone;
  final String? userEmail;
  final String? userDob;
  final String? userGender;
  final String? userAddress;

  /// The date the account was created. Null when there is no account loaded.
  final String? joinDate;

  final String selectedQuality;
  final bool notificationsEnabled;
  final bool testRemindersEnabled;
  final VoidCallback onEditProfile;
  final ValueChanged<bool> onNotificationsChanged;
  final ValueChanged<bool> onTestRemindersChanged;
  final VoidCallback onShowQualityPicker;
  final VoidCallback onChangePassword;
  final VoidCallback onSignOut;

  const AccountAndHelpTab({
    super.key,
    this.userPhone,
    this.userEmail,
    this.userDob,
    this.userGender,
    this.userAddress,
    this.joinDate,
    required this.selectedQuality,
    required this.notificationsEnabled,
    required this.testRemindersEnabled,
    required this.onEditProfile,
    required this.onNotificationsChanged,
    required this.onTestRemindersChanged,
    required this.onShowQualityPicker,
    required this.onChangePassword,
    required this.onSignOut,
  });

  /// True only when the account actually carries this detail.
  static bool _has(String? value) => value != null && value.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final chevron = Icon(
      Icons.chevron_right_rounded,
      size: 18,
      color: context.palette.textSecondary,
    );

    // One row per detail we have. A missing detail is not a blank row and not
    // a dash - the row is simply not built.
    final detailRows = <Widget>[
      if (_has(userPhone))
        ProfileInfoTile(
          icon: Icons.phone_android_rounded,
          iconColor: const Color(0xFF10B981),
          label: 'Mobile Number',
          value: userPhone!,
          onTap: onEditProfile,
        ),
      if (_has(userEmail))
        ProfileInfoTile(
          icon: Icons.mail_outline_rounded,
          iconColor: const Color(0xFF0078FF),
          label: 'Email Address',
          value: userEmail!,
          onTap: onEditProfile,
        ),
      if (_has(userDob))
        ProfileInfoTile(
          icon: Icons.cake_rounded,
          iconColor: const Color(0xFFF59E0B),
          label: 'Date of Birth',
          value: userDob!,
          onTap: onEditProfile,
          trailing: chevron,
        ),
      if (_has(userGender))
        ProfileInfoTile(
          icon: Icons.person_outline_rounded,
          iconColor: const Color(0xFF8B5CF6),
          label: 'Gender',
          value: userGender!,
          onTap: onEditProfile,
          trailing: chevron,
        ),
      if (_has(userAddress))
        ProfileInfoTile(
          icon: Icons.home_work_rounded,
          iconColor: const Color(0xFF0284C7),
          label: 'Residential Address',
          value: userAddress!,
          onTap: onEditProfile,
          trailing: chevron,
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // With no details at all the panel would be an empty box, so it is
        // left out and the Edit button in the hero card is the way in.
        if (detailRows.isNotEmpty) ...[
        ProfileSectionCard(
          title: 'Personal & Contact Details',
          icon: Icons.person_pin_rounded,
          action: InkWell(
            onTap: onEditProfile,
            borderRadius: AppRadii.pillAll,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.md,
                vertical: AppSpace.sm,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFF0078FF).withValues(alpha: 0.12),
                borderRadius: AppRadii.pillAll,
                border: Border.all(
                  color: const Color(0xFF0078FF).withValues(alpha: 0.3),
                  width: 0.8,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.edit_rounded, size: 13, color: Color(0xFF0078FF)),
                  const SizedBox(width: AppSpace.xs),
                  Text(
                    'Edit Details',
                    style: context.caption.copyWith(
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF0078FF),
                    ),
                  ),
                ],
              ),
            ),
          ),
          children: [
            for (var i = 0; i < detailRows.length; i++) ...[
              if (i > 0) const SizedBox(height: AppSpace.sm),
              detailRows[i],
            ],
          ],
        ),

        const SizedBox(height: AppSpace.lg),
        ],

        // Preferences & Study Settings
        ProfileSectionCard(
          title: 'Preferences & Study Settings',
          icon: Icons.tune_rounded,
          children: [
            ProfileSettingTile(
              icon: Icons.notifications_active_rounded,
              iconColor: const Color(0xFF0078FF),
              title: 'Live Class Reminders',
              subtitle: 'Get notified 15 mins before lectures',
              trailing: Switch.adaptive(
                value: notificationsEnabled,
                activeTrackColor: const Color(0xFF0078FF),
                onChanged: onNotificationsChanged,
              ),
            ),
            const SizedBox(height: AppSpace.md),
            ProfileSettingTile(
              icon: Icons.assignment_turned_in_rounded,
              iconColor: const Color(0xFF7C3AED),
              title: 'Test Series Deadlines',
              subtitle: 'Alerts when new mock test papers go live',
              trailing: Switch.adaptive(
                value: testRemindersEnabled,
                activeTrackColor: const Color(0xFF7C3AED),
                onChanged: onTestRemindersChanged,
              ),
            ),
            const SizedBox(height: AppSpace.md),
            ProfileSettingTile(
              icon: Icons.video_library_rounded,
              iconColor: const Color(0xFF059669),
              title: 'Video Download Quality',
              subtitle: 'Preferred offline lecture resolution',
              onTap: onShowQualityPicker,
              trailing: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.sm,
                  vertical: AppSpace.xs,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF059669).withValues(alpha: 0.12),
                  borderRadius: AppRadii.smAll,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      selectedQuality,
                      style: context.caption.copyWith(
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF059669),
                      ),
                    ),
                    const SizedBox(width: AppSpace.xs),
                    const Icon(Icons.arrow_forward_ios_rounded, size: 11, color: Color(0xFF059669)),
                  ],
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: AppSpace.lg),

        // Security & Access
        ProfileSectionCard(
          title: 'Security & Access',
          icon: Icons.security_rounded,
          children: [
            ProfileDocumentTile(
              icon: Icons.key_rounded,
              iconColor: const Color(0xFF0078FF),
              title: 'Change Password',
              subtitle: 'Update account authentication password',
              actionLabel: 'Update',
              onTap: onChangePassword,
            ),
            // An "Active Device: Android Tablet / Phone - Connected" row used
            // to sit here. Nothing detected the device; it said Android on an
            // iPhone too.
            // TODO(backend): to list sessions honestly the server would have
            // to return them - e.g. a `sessions` list of { device, lastSeenAt,
            // current } - and the app would show that, with a way to sign a
            // session out.
            if (_has(joinDate)) ...[
              const SizedBox(height: AppSpace.md),
              ProfileInfoTile(
                icon: Icons.lock_clock_rounded,
                iconColor: const Color(0xFFF59E0B),
                label: 'Member Since',
                value: joinDate!,
              ),
            ],
          ],
        ),

        const SizedBox(height: AppSpace.lg),

        // Roots Ludhiana Help & Support
        ProfileSectionCard(
          title: 'Roots Classes Help & Support',
          icon: Icons.support_agent_rounded,
          children: [
            ProfileDocumentTile(
              icon: Icons.phone_in_talk_rounded,
              iconColor: const Color(0xFF10B981),
              title: 'Helpline & Counselor',
              subtitle: '+91 98775-15330 • Student Support Desk',
              actionLabel: 'Number',
              actionIcon: Icons.phone_rounded,
              onTap: () {
                // This used to say "Dialing Ludhiana Support: ..." while
                // placing no call. It gives the number to dial instead.
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Student support: +91 98775-15330'),
                    backgroundColor: Color(0xFF10B981),
                  ),
                );
              },
            ),
            const SizedBox(height: AppSpace.md),
            ProfileDocumentTile(
              icon: Icons.location_on_rounded,
              iconColor: const Color(0xFFFB0500),
              title: 'Offline Flagship Center',
              subtitle: 'Gill Rd, Opp. ITI College, Shilapuri, Ludhiana',
              actionLabel: 'Details',
              actionIcon: Icons.arrow_forward_ios_rounded,
              onTap: () => AppNavigator.push(context, const OfflineCenterScreen()),
            ),
            const SizedBox(height: AppSpace.md),
            ProfileDocumentTile(
              icon: Icons.description_outlined,
              iconColor: const Color(0xFF6366F1),
              title: 'Terms of Service',
              subtitle: 'Student admission & platform terms',
              actionLabel: 'View',
              onTap: () => AppNavigator.push(context, const TermsConditionsScreen()),
            ),
            const SizedBox(height: AppSpace.md),
            ProfileDocumentTile(
              icon: Icons.privacy_tip_outlined,
              iconColor: const Color(0xFF0EA5E9),
              title: 'Privacy Policy',
              subtitle: 'Data protection and student privacy',
              actionLabel: 'View',
              onTap: () => AppNavigator.push(context, const PrivacyPolicyScreen()),
            ),
          ],
        ),

        const SizedBox(height: AppSpace.xl),

        // Sign Out Button
        CustomButton(
          text: 'Sign Out from App',
          backgroundColor: context.palette.card,
          textColor: AppColors.error,
          icon: Icons.logout_rounded,
          onPressed: onSignOut,
        ),
      ],
    );
  }
}

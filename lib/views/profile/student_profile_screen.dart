import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/classes_controller.dart';
import '../../controllers/test_series_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/app_navigator.dart';
import '../../models/user_model.dart';
import '../auth/forgot_password_screen.dart';
import '../auth/login_screen.dart';
import '../center/offline_center_screen.dart';
import '../help/faq_screen.dart';
import '../legal/privacy_policy_screen.dart';
import '../legal/terms_conditions_screen.dart';
import '../widgets/contact_card.dart';
import '../widgets/menu_card.dart';
import 'delete_account_screen.dart';
import 'edit_profile_screen.dart';
import 'fee_receipts_screen.dart';
import 'student_id_card_screen.dart';
import 'widgets/profile_hero_card.dart';

class StudentProfileScreen extends StatelessWidget {
  const StudentProfileScreen({super.key});

  static String? _orNull(String? value) =>
      (value == null || value.trim().isEmpty) ? null : value.trim();

  /// How much of the detail on the edit screen is filled in, 0..1.
  static double _completionFor(UserModel user) {
    final fields = [
      user.phone,
      user.currentClass,
      user.interestedCourse,
      user.gender,
      user.address,
      user.dateofBirth,
    ];
    return fields.where((f) => _orNull(f) != null).length / fields.length;
  }

  @override
  Widget build(BuildContext context) {
    // This screen stays mounted behind the other tabs, so it listens to single
    // values rather than to whole controllers.
    final user = context.select<AuthController, UserModel?>(
      (c) => c.currentUser,
    );
    final enrolled = context.select<ClassesController, int?>(
      (c) => c.hasLoaded ? c.enrolledClasses.length : null,
    );
    final tests = context.select<TestSeriesController, int?>(
      (c) => c.hasLoaded ? c.userAttempts.length : null,
    );

    final name = _orNull(user?.name) ?? 'Student';
    final course = _orNull(user?.interestedCourse);
    final className = _orNull(user?.currentClass);

    void edit() => AppNavigator.push(context, EditProfileScreen(user: user));

    return RefreshIndicator(
      onRefresh: () => Future.wait([
        context.read<AuthController>().initialize(),
        context.read<ClassesController>().fetchClasses(),
        context.read<TestSeriesController>().fetchTestSeries(),
      ]),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpace.lg),
        children: [
          ProfileHeroCard(
            userName: name,
            userEmail: _orNull(user?.email),
            photoUrl: user?.avatarUrl,
            userCourse: course,
            userClass: className,
            enrolledCount: enrolled,
            testsCount: tests,
            profileCompletion: user == null ? null : _completionFor(user),
            onEditProfile: edit,
          ),
          const _Heading('Account'),
          MenuCard(
            rows: [
              MenuRow(
                icon: Icons.person_rounded,
                color: AppColors.primary,
                title: 'Edit profile',
                onTap: edit,
              ),
              MenuRow(
                icon: Icons.badge_rounded,
                color: const Color(0xFF059669),
                title: 'Student ID card',
                onTap: () => AppNavigator.push(
                  context,
                  StudentIdCardScreen(
                    studentName: name,
                    studentId: _orNull(user?.id),
                    course: course,
                    className: className,
                    phone: _orNull(user?.phone),
                  ),
                ),
              ),
              MenuRow(
                icon: Icons.receipt_long_rounded,
                color: const Color(0xFFD97706),
                title: 'Fee receipts',
                onTap: () =>
                    AppNavigator.push(context, const FeeReceiptsScreen()),
              ),
              MenuRow(
                icon: Icons.lock_rounded,
                color: const Color(0xFF7C3AED),
                title: 'Change password',
                // By emailed OTP: the server has no route that takes the old
                // password.
                onTap: () =>
                    AppNavigator.push(context, const ForgotPasswordScreen()),
              ),
            ],
          ),
          const _Heading('Contact us'),
          const ContactCard(),
          const _Heading('More'),
          MenuCard(
            rows: [
              MenuRow(
                icon: Icons.location_on_rounded,
                color: AppColors.error,
                title: 'Ludhiana centre',
                onTap: () =>
                    AppNavigator.push(context, const OfflineCenterScreen()),
              ),
              MenuRow(
                icon: Icons.help_rounded,
                color: const Color(0xFF0891B2),
                title: 'Help & FAQs',
                onTap: () => AppNavigator.push(context, const FaqScreen()),
              ),
              MenuRow(
                icon: Icons.description_rounded,
                color: const Color(0xFF64748B),
                title: 'Terms of service',
                onTap: () =>
                    AppNavigator.push(context, const TermsConditionsScreen()),
              ),
              MenuRow(
                icon: Icons.shield_rounded,
                color: const Color(0xFF64748B),
                title: 'Privacy policy',
                onTap: () =>
                    AppNavigator.push(context, const PrivacyPolicyScreen()),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.lg),
          OutlinedButton.icon(
            onPressed: () => _confirmSignOut(context),
            style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.error,
              backgroundColor: context.palette.card,
            ),
            icon: const Icon(Icons.logout_rounded, size: 18),
            label: const Text('Sign out'),
          ),
          const SizedBox(height: AppSpace.xs),
          TextButton(
            onPressed: () =>
                AppNavigator.push(context, const DeleteAccountScreen()),
            style: TextButton.styleFrom(
              foregroundColor: context.palette.textSecondary,
            ),
            child: const Text('Delete account'),
          ),
        ],
      ),
    );
  }

  void _confirmSignOut(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text(AppStrings.logoutConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () async {
              Navigator.pop(ctx);
              await context.read<AuthController>().logout();
              if (context.mounted) {
                AppNavigator.pushAndRemoveUntil(context, const LoginScreen());
              }
            },
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  final String text;

  const _Heading(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.xs,
          AppSpace.lg,
          0,
          6,
        ),
        child: Text(
          text,
          style: context.subtitle.copyWith(fontWeight: FontWeight.w700),
        ),
      );
}

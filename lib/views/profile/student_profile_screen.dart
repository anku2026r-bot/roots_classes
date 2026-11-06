import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_tokens.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/classes_controller.dart';
import '../../controllers/test_series_controller.dart';
import '../../models/user_model.dart';
import '../auth/login_screen.dart';
import '../../core/utils/app_navigator.dart';
import 'edit_profile_screen.dart';
import 'student_id_card_screen.dart';
import 'fee_receipts_screen.dart';
import 'change_password_screen.dart';
import 'video_quality_screen.dart';
import 'widgets/academics_tab.dart';
import 'widgets/account_and_help_tab.dart';
import 'widgets/id_and_receipts_tab.dart';
import 'widgets/profile_hero_card.dart';

class StudentProfileScreen extends StatefulWidget {
  const StudentProfileScreen({super.key});

  @override
  State<StudentProfileScreen> createState() => _StudentProfileScreenState();
}

class _StudentProfileScreenState extends State<StudentProfileScreen> {
  bool _notificationsEnabled = true;
  bool _testRemindersEnabled = true;
  String _selectedQuality = 'High (720p)';
  int _selectedTabIndex = 0;

  @override
  Widget build(BuildContext context) {
    // This screen stays mounted inside an IndexedStack, so watching the three
    // controllers whole meant rebuilding all of it on every notify from any of
    // them - including the once-a-second cooldown ticks in AuthController.
    // Each select below subscribes to one value with a working ==:
    // the user object (replaced wholesale when the profile changes) and two
    // plain counts.
    final user = context.select<AuthController, UserModel?>(
      (c) => c.currentUser,
    );
    final enrolledCount = context.select<ClassesController, int>(
      (c) => c.classes.where((item) => item.isEnrolled).length,
    );
    final testsCount = context.select<TestSeriesController, int>(
      (c) => c.userAttempts.length,
    );

    final userName = (user != null && user.name.isNotEmpty) ? user.name : 'Aman Sharma';
    final userEmail = (user != null && user.email.isNotEmpty) ? user.email : 'student@rootsclasses.com';
    final userPhone = (user != null && (user.phone?.isNotEmpty ?? false)) ? user.phone! : '+91 98775-15330';
    final userClass = (user != null && (user.currentClass?.isNotEmpty ?? false)) ? user.currentClass! : '11th Standard';
    final userCourse = (user != null && (user.interestedCourse?.isNotEmpty ?? false)) ? user.interestedCourse! : 'Medical (NEET)';
    final userGender = (user != null && (user.gender?.isNotEmpty ?? false)) ? user.gender! : 'Male';
    final userAddress = (user != null && (user.address?.isNotEmpty ?? false)) ? user.address! : 'Model Town, Ludhiana, Punjab';
    final userDob = (user != null && (user.dateofBirth?.isNotEmpty ?? false)) ? user.dateofBirth! : '15-04-2006';
    final isVerified = user?.isEmailVerified ?? true;
    final studentId = 'RC-${(user?.id.hashCode.abs() ?? 1024) % 90000 + 10000}';
    final joinDate = user != null
        ? '${user.createdAt.day}/${user.createdAt.month}/${user.createdAt.year}'
        : '12/10/2026';

    return RefreshIndicator(
      color: context.colors.primary,
      onRefresh: () async {
        await Future.wait([
          context.read<AuthController>().initialize(),
          context.read<ClassesController>().fetchClasses(),
          context.read<TestSeriesController>().fetchTestSeries(),
          Future.delayed(const Duration(milliseconds: 350)),
        ]);
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpace.pageGutter,
          AppSpace.md,
          AppSpace.pageGutter,
          AppSpace.xl,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. EXECUTIVE EDTECH HERO BANNER & STUDENT BADGE CARD
                ProfileHeroCard(
                  userName: userName,
                  userEmail: userEmail,
                  studentId: studentId,
                  userCourse: userCourse,
                  userClass: userClass,
                  isVerified: isVerified,
                  enrolledCount: enrolledCount,
                  testsCount: testsCount,
                  onEditProfile: () => _showEditProfileDialog(
                    context,
                    context.read<AuthController>(),
                  ),
                ),

                const SizedBox(height: AppSpace.lg),

                // 2. MODERN SEGMENTED TABS
                // The selected pill animates, so it repaints on its own rather
                // than with the whole page.
                RepaintBoundary(
                  child: Container(
                    padding: const EdgeInsets.all(AppSpace.xs),
                    decoration: BoxDecoration(
                      color: context.palette.inputFill,
                      borderRadius: AppRadii.lgAll,
                      border: Border.all(color: context.palette.border),
                    ),
                    child: Row(
                      children: [
                        _buildSegmentTab(0, 'Academics', Icons.school_rounded),
                        _buildSegmentTab(1, 'ID & Receipts', Icons.badge_rounded),
                        _buildSegmentTab(2, 'Account & Help', Icons.manage_accounts_rounded),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: AppSpace.lg),

                // 3. TAB CONTENT
                if (_selectedTabIndex == 0)
                  AcademicsTab(
                    enrolledCount: enrolledCount,
                    testsCount: testsCount,
                    userClass: userClass,
                    userCourse: userCourse,
                  )
                else if (_selectedTabIndex == 1)
                  IdAndReceiptsTab(
                    onShowIdCard: () => _showStudentIdCard(
                      context,
                      studentName: userName,
                      studentId: studentId,
                      course: userCourse,
                      className: userClass,
                      phone: userPhone,
                    ),
                    onShowReceipts: () => _showReceiptsModal(context),
                  )
                else
                  AccountAndHelpTab(
                    userPhone: userPhone,
                    userEmail: userEmail,
                    userDob: userDob,
                    userGender: userGender,
                    userAddress: userAddress,
                    joinDate: joinDate,
                    selectedQuality: _selectedQuality,
                    notificationsEnabled: _notificationsEnabled,
                    testRemindersEnabled: _testRemindersEnabled,
                    onEditProfile: () => _showEditProfileDialog(
                      context,
                      context.read<AuthController>(),
                    ),
                    onNotificationsChanged: (val) {
                      setState(() => _notificationsEnabled = val);
                    },
                    onTestRemindersChanged: (val) {
                      setState(() => _testRemindersEnabled = val);
                    },
                    onShowQualityPicker: () => _showQualityPicker(context),
                    onChangePassword: () => _showChangePasswordDialog(context),
                    onSignOut: () => _showLogoutConfirmation(context),
                  ),

                const SizedBox(height: AppSpace.xl),

                Center(
                  child: Text(
                    'Roots Classes App v2.4.0 • Made with â\u009d¤ï¸\u008f in Punjab',
                    style: context.caption,
                  ),
                ),

                const SizedBox(height: AppSpace.xl),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSegmentTab(int index, String label, IconData icon) {
    final isSelected = _selectedTabIndex == index;
    final palette = context.palette;

    final foreground = isSelected
        ? (context.isDark ? Colors.white : context.colors.primary)
        : palette.textSecondary;

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTabIndex = index),
        child: AnimatedContainer(
          duration: AppMotion.fast,
          curve: AppMotion.enter,
          padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
          decoration: BoxDecoration(
            color: isSelected
                ? (context.isDark ? context.colors.primary : palette.card)
                : Colors.transparent,
            borderRadius: AppRadii.mdAll,
            boxShadow: isSelected ? AppShadows.card(context.isDark) : AppShadows.none,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 14, color: foreground),
              const SizedBox(width: AppSpace.xs),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.caption.copyWith(
                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                    color: isSelected ? palette.textPrimary : palette.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showEditProfileDialog(BuildContext context, AuthController auth) {
    final user = auth.currentUser;
    AppNavigator.push(context, EditProfileScreen(user: user));
  }

  void _showStudentIdCard(
    BuildContext context, {
    required String studentName,
    required String studentId,
    required String course,
    required String className,
    required String phone,
  }) {
    AppNavigator.push(
      context,
      StudentIdCardScreen(
        studentName: studentName,
        studentId: studentId,
        course: course,
        className: className,
        phone: phone,
      ),
    );
  }

  void _showReceiptsModal(BuildContext context) {
    AppNavigator.push(context, const FeeReceiptsScreen());
  }

  void _showQualityPicker(BuildContext context) async {
    final result = await AppNavigator.push<String>(
      context,
      VideoQualityScreen(currentQuality: _selectedQuality),
    );
    if (!mounted) return;
    if (result != null) {
      setState(() => _selectedQuality = result);
    }
  }

  void _showChangePasswordDialog(BuildContext context) {
    AppNavigator.push(context, const ChangePasswordScreen());
  }

  void _showLogoutConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: AppRadii.xlAll),
        title: Text(
          AppStrings.logoutConfirmTitle,
          style: context.title.copyWith(fontWeight: FontWeight.bold),
        ),
        content: Text(AppStrings.logoutConfirmMessage, style: context.body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error, foregroundColor: Colors.white),
            onPressed: () async {
              Navigator.pop(ctx);
              final auth = context.read<AuthController>();
              await auth.logout();
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }
}

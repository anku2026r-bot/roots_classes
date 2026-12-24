import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/classes_controller.dart';
import '../../controllers/test_series_controller.dart';
import '../../models/user_model.dart';
import '../auth/login_screen.dart';
import 'app_card.dart';
import 'app_logo.dart';
import 'bouncing_pressable.dart';
import 'stat_tile.dart';
import '../../core/utils/app_navigator.dart';
import '../materials/study_materials_screen.dart';
import '../videos/free_videos_screen.dart';
import '../doubts/ask_doubt_screen.dart';
import '../help/faq_screen.dart';
import '../about/about_us_screen.dart';
import '../center/offline_center_screen.dart';
import '../counseling/academic_counseling_screen.dart';

class AppDrawer extends StatelessWidget {
  final Function(int tabIndex)? onNavigateTab;

  const AppDrawer({super.key, this.onNavigateTab});

  /// `<course> Aspirant • Class <class>` from whichever parts the account has,
  /// or null when it has neither.
  static String? _targetFor(UserModel? user) {
    if (user == null) return null;
    final course = user.interestedCourse;
    final className = user.currentClass;
    final hasCourse = course != null && course.isNotEmpty;
    final hasClass = className != null && className.isNotEmpty;
    if (hasCourse && hasClass) return '$className • $course';
    if (hasCourse) return course;
    if (hasClass) return className;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    // The drawer stays mounted while it is open, so it used to rebuild on every
    // notify from all three controllers. It needs the user object and two
    // counts, nothing else.
    final user = context.select<AuthController, UserModel?>(
      (c) => c.currentUser,
    );
    final isAuthenticated = context.select<AuthController, bool>(
      (c) => c.isAuthenticated,
    );
    // Nullable on purpose. Before a controller has loaded there is no count to
    // show, and a 0 in that slot reads as a measured "you have none". Null
    // means "not loaded yet" and the figure is left out until it is known; 0
    // from a loaded controller is shown, because then it is the real answer.
    final enrolledCount = context.select<ClassesController, int?>(
      (c) => c.hasLoaded ? c.enrolledClasses.length : null,
    );
    final testAttemptsCount = context.select<TestSeriesController, int?>(
      (c) => c.hasLoaded ? c.userAttempts.length : null,
    );

    return Drawer(
      width: 300,
      backgroundColor: palette.surface,
      // The drawer slides in over the page: rasterise it once and move the
      // layer, instead of repainting the whole panel every frame.
      child: RepaintBoundary(
        child: Column(
          children: [
            // 1. Header (User profile banner or guest banner)
            _DrawerHeader(
              isAuthenticated: isAuthenticated,
              userName: (user != null && user.name.isNotEmpty)
                  ? user.name
                  : 'Aspirant',
              userEmail: user?.email ?? '',
              userPhone: user?.phone ?? '',
              // Built from whichever of the two fields the account carries, and
              // null when it carries neither. It used to fall back to the
              // academy's tagline in the student's own target slot, and when
              // only the course was set it rendered "NEET Aspirant • Class "
              // with nothing after "Class".
              userTarget: _targetFor(user),
              // The blue tick was drawn for every signed-in name regardless of
              // whether the account is verified.
              isEmailVerified: user?.isEmailVerified ?? false,
              onLoginPressed: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              },
            ),

            // 2. Quick stats pill for logged in student.
            //
            // Two real counts. The third used to be a fixed "100% / RSAT Aid",
            // which is not a figure about this student at all - it sat in a row
            // of their own numbers claiming they hold a full fee waiver. It is
            // gone; the RSAT scholarship page is still in the list below.
            if (isAuthenticated)
              _QuickStats(
                enrolledCount: enrolledCount,
                testAttemptsCount: testAttemptsCount,
                onOpenEnrolled: () {
                  Navigator.pop(context);
                  if (onNavigateTab != null) onNavigateTab!(3); // My Learnings
                },
                onOpenTests: () {
                  Navigator.pop(context);
                  if (onNavigateTab != null) onNavigateTab!(2); // Test series
                },
              ),

            // 3. Scrollable List of Navigation items
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.sm,
                  vertical: AppSpace.xs,
                ),
                children: [
                  const _SectionTitle('LEARN'),
                  _DrawerTile(
                    icon: Icons.school_rounded,
                    iconColor: AppColors.primary,
                    title: 'Courses',
                    onTap: () {
                      Navigator.pop(context);
                      onNavigateTab?.call(1);
                    },
                  ),
                  _DrawerTile(
                    icon: Icons.assignment_rounded,
                    iconColor: const Color(0xFFD97706),
                    title: 'Tests',
                    onTap: () {
                      Navigator.pop(context);
                      onNavigateTab?.call(2);
                    },
                  ),
                  _DrawerTile(
                    icon: Icons.menu_book_rounded,
                    iconColor: const Color(0xFF7C3AED),
                    title: 'My learning',
                    onTap: () {
                      Navigator.pop(context);
                      onNavigateTab?.call(3);
                    },
                  ),
                  _DrawerTile(
                    icon: Icons.play_circle_rounded,
                    iconColor: const Color(0xFFE11D48),
                    title: 'Videos',
                    onTap: () {
                      Navigator.pop(context);
                      AppNavigator.push(context, const FreeVideosScreen());
                    },
                  ),
                  _DrawerTile(
                    icon: Icons.description_rounded,
                    iconColor: const Color(0xFF059669),
                    title: 'Notes',
                    onTap: () {
                      Navigator.pop(context);
                      AppNavigator.push(context, const StudyMaterialsScreen());
                    },
                  ),
                  const Divider(
                    height: AppSpace.lg,
                    indent: AppSpace.sm,
                    endIndent: AppSpace.sm,
                  ),
                  const _SectionTitle('HELP'),
                  _DrawerTile(
                    icon: Icons.forum_rounded,
                    iconColor: const Color(0xFF7C3AED),
                    title: 'Ask a doubt',
                    onTap: () {
                      Navigator.pop(context);
                      AppNavigator.push(context, const AskDoubtScreen());
                    },
                  ),
                  _DrawerTile(
                    icon: Icons.support_agent_rounded,
                    iconColor: AppColors.primary,
                    title: 'Admission & counselling',
                    onTap: () {
                      Navigator.pop(context);
                      AppNavigator.push(
                        context,
                        const AcademicCounselingScreen(),
                      );
                    },
                  ),
                  _DrawerTile(
                    icon: Icons.location_on_rounded,
                    iconColor: AppColors.error,
                    title: 'Ludhiana centre',
                    onTap: () {
                      Navigator.pop(context);
                      AppNavigator.push(context, const OfflineCenterScreen());
                    },
                  ),
                  _DrawerTile(
                    icon: Icons.help_rounded,
                    iconColor: const Color(0xFF0891B2),
                    title: 'Help & FAQs',
                    onTap: () {
                      Navigator.pop(context);
                      AppNavigator.push(context, const FaqScreen());
                    },
                  ),
                  _DrawerTile(
                    icon: Icons.info_rounded,
                    iconColor: const Color(0xFF64748B),
                    title: 'About us',
                    onTap: () {
                      Navigator.pop(context);
                      AppNavigator.push(context, const AboutUsScreen());
                    },
                  ),
                ],
              ),
            ),

            // 4. Drawer Footer (Version & Logout)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.md,
                vertical: AppSpace.xs,
              ),
              decoration: BoxDecoration(
                color: palette.background,
                border: Border(top: BorderSide(color: palette.border)),
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Roots Classes v1.0.2',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.caption.copyWith(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            'Made with ❤️ in Punjab',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.caption.copyWith(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpace.xs),
                    if (isAuthenticated)
                      TextButton.icon(
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: () {
                          final auth = context.read<AuthController>();
                          Navigator.pop(context);
                          _showLogoutConfirmation(context, auth);
                        },
                        icon: const Icon(
                          Icons.logout_rounded,
                          size: 15,
                          color: AppColors.error,
                        ),
                        label: Text(
                          'Log Out',
                          style: context.caption.copyWith(
                            color: AppColors.error,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      )
                    else
                      TextButton.icon(
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const LoginScreen(),
                            ),
                          );
                        },
                        icon: const Icon(
                          Icons.login_rounded,
                          size: 15,
                          color: AppColors.primary,
                        ),
                        label: Text(
                          'Sign In',
                          style: context.caption.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static void _showLogoutConfirmation(
    BuildContext context,
    AuthController auth,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: AppRadii.xlAll),
        title: Row(
          children: [
            const Icon(Icons.logout_rounded, color: AppColors.error),
            const SizedBox(width: AppSpace.sm),
            Text(
              'Sign Out',
              style: ctx.title.copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Text(
          'Are you sure you want to sign out from Roots Classes?',
          style: ctx.body,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () async {
              // Taken first: this drawer is gone by the time logout ends.
              final navigator = Navigator.of(ctx, rootNavigator: true);
              navigator.pop();
              await auth.logout();
              navigator.pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
            child: const Text(
              'Sign Out',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

/// The quick-stats strip under the drawer header.
///
/// Shows only the counts that are known. With neither known it renders
/// nothing at all, rather than a bordered box holding two zeros.
class _QuickStats extends StatelessWidget {
  final int? enrolledCount;
  final int? testAttemptsCount;
  final VoidCallback onOpenEnrolled;
  final VoidCallback onOpenTests;

  const _QuickStats({
    required this.enrolledCount,
    required this.testAttemptsCount,
    required this.onOpenEnrolled,
    required this.onOpenTests,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    final tiles = <Widget>[
      if (enrolledCount != null)
        BouncingPressable(
          onTap: onOpenEnrolled,
          child: StatTile(
            icon: Icons.school_rounded,
            tone: AppColors.primary,
            value: '${enrolledCount!}',
            label: 'Enrolled',
          ),
        ),
      if (testAttemptsCount != null)
        BouncingPressable(
          onTap: onOpenTests,
          child: StatTile(
            icon: Icons.assignment_turned_in_rounded,
            tone: AppColors.accent,
            value: '${testAttemptsCount!}',
            label: 'Tests Taken',
          ),
        ),
    ];

    if (tiles.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpace.md,
        vertical: AppSpace.xs,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.md,
        vertical: AppSpace.sm,
      ),
      decoration: BoxDecoration(
        color: palette.background,
        borderRadius: AppRadii.lgAll,
        border: Border.all(color: palette.border),
      ),
      child: Row(
        children: [
          for (var i = 0; i < tiles.length; i++) ...[
            if (i > 0) const _StatDivider(),
            Expanded(child: tiles[i]),
          ],
        ],
      ),
    );
  }
}

/// The hairline between two figures in the quick-stats row.
class _StatDivider extends StatelessWidget {
  const _StatDivider();

  @override
  Widget build(BuildContext context) {
    return Container(height: 28, width: 1, color: context.palette.border);
  }
}

class _DrawerHeader extends StatelessWidget {
  final bool isAuthenticated;
  final String userName;
  final String userEmail;
  final String userPhone;

  /// Null when the account says nothing about the student's target, in which
  /// case the line is left out.
  final String? userTarget;

  final bool isEmailVerified;
  final VoidCallback onLoginPressed;

  const _DrawerHeader({
    required this.isAuthenticated,
    required this.userName,
    required this.userEmail,
    required this.userPhone,
    required this.userTarget,
    required this.isEmailVerified,
    required this.onLoginPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + AppSpace.sm,
        bottom: AppSpace.md,
        left: AppSpace.md,
        right: AppSpace.sm,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF0A1628), // Website deep navy
            Color(0xFF005BD6), // Saturated blue
            Color(0xFF0078FF), // Website electric royal blue
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 1.5),
            ),
            child: CircleAvatar(
              radius: 20,
              backgroundColor: Colors.white,
              child: isAuthenticated
                  ? Text(
                      userName.isNotEmpty ? userName[0].toUpperCase() : 'S',
                      style: context.subtitle.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    )
                  : const AppLogo(
                      iconSize: 24,
                      showTagline: false,
                      isCompact: true,
                    ),
            ),
          ),
          const SizedBox(width: AppSpace.sm),
          Expanded(
            child: isAuthenticated
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              userName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.label.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          if (isEmailVerified) ...[
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.verified_rounded,
                              color: Color(0xFF38BDF8),
                              size: 15,
                            ),
                          ],
                        ],
                      ),
                      if (userTarget != null) ...[
                        const SizedBox(height: 1),
                        Text(
                          userTarget!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.caption.copyWith(
                            fontSize: 12,
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                      if (userEmail.isNotEmpty || userPhone.isNotEmpty) ...[
                        const SizedBox(height: 1),
                        Text(
                          userEmail.isNotEmpty ? userEmail : userPhone,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.caption.copyWith(
                            fontSize: 12,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Welcome, Aspirant!',
                        style: context.label.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      SizedBox(
                        height: 28,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: AppColors.primary,
                            minimumSize: const Size(0, 28),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 0,
                            ),
                            textStyle: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          onPressed: onLoginPressed,
                          child: const Text('Login / Register'),
                        ),
                      ),
                    ],
                  ),
          ),
          IconButton(
            icon: const Icon(
              Icons.close_rounded,
              color: Colors.white70,
              size: 18,
            ),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        left: AppSpace.sm,
        top: AppSpace.sm,
        bottom: AppSpace.xs,
      ),
      child: Text(
        title,
        style: context.caption.copyWith(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

class _DrawerTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final VoidCallback onTap;

  const _DrawerTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return BouncingPressable(
      onTap: onTap,
      lowerBound: 0.97,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.sm,
          vertical: 6,
        ),
        child: Row(
          children: [
            AppIconTile(icon: icon, color: iconColor, size: 36),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.label.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 16,
              color: context.palette.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

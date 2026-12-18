import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_tokens.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/classes_controller.dart';
import '../../controllers/test_series_controller.dart';
import '../auth/login_screen.dart';
import '../classes/classes_screen.dart';
import '../classes/class_detail_screen.dart';
import '../test_series/test_series_screen.dart';
import '../test_series/test_result_screen.dart';
import 'package:flutter/services.dart';
import '../widgets/app_card.dart';
import '../widgets/app_drawer.dart';
import '../widgets/app_logo.dart';
import '../widgets/empty_state.dart';
import 'home_view.dart';
import '../profile/student_profile_screen.dart';
import '../notifications/notifications_screen.dart';
import '../../core/utils/app_navigator.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _selectedTabIndex = 0;

  static const List<String> _titles = [
    'Roots Classes',
    'Classes',
    'Tests',
    'My Learning',
    'Profile',
  ];

  void _showNotificationsModal(BuildContext context) {
    AppNavigator.push(context, const NotificationsScreen());

  }

  void _selectTab(int index) {
    setState(() {
      _selectedTabIndex = index;
    });
  }

  /// Builds one tab. Called once per tab, the first time the student opens it,
  /// so the other four screens cost nothing until they are needed.
  Widget _buildTab(BuildContext context, int index) {
    switch (index) {
      case 0:
        return HomeView(
          onOpenDrawer: () => _scaffoldKey.currentState?.openDrawer(),
          onNavigateTab: _selectTab,
        );
      case 1:
        return const ClassesScreen();
      case 2:
        return const TestSeriesScreen();
      case 3:
        return const _MyLearningsView();
      default:
        return const _ProfileView();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: AppDrawer(
        onNavigateTab: _selectTab,
      ),
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        leading: Center(
          child: Padding(
            padding: const EdgeInsets.only(left: AppSpace.md),
            child: InkWell(
              onTap: () => _scaffoldKey.currentState?.openDrawer(),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: context.isDark
                      ? Colors.white.withValues(alpha: 0.08)
                      : Colors.black.withValues(alpha: 0.04),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: context.isDark
                        ? Colors.white.withValues(alpha: 0.12)
                        : Colors.black.withValues(alpha: 0.06),
                    width: 1,
                  ),
                ),
                child: const Icon(Icons.notes_rounded, size: 20),
              ),
            ),
          ),
        ),
        leadingWidth: 56,
        titleSpacing: AppSpace.sm,
        title: _selectedTabIndex == 0
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AppLogo(iconSize: 32, showTagline: false, isCompact: true),
                  const SizedBox(width: AppSpace.sm),
                  Text(
                    'Roots Classes',
                    style: context.subtitle.copyWith(
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.2,
                    ),
                  ),
                ],
              )
            : Text(
                _titles[_selectedTabIndex],
                style: context.title.copyWith(
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.2,
                ),
              ),
        actions: [
          // Clean Modern Notification Bell Button
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: AppSpace.md),
              child: InkWell(
                onTap: () => _showNotificationsModal(context),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: context.isDark
                        ? Colors.white.withValues(alpha: 0.08)
                        : Colors.black.withValues(alpha: 0.04),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: context.isDark
                          ? Colors.white.withValues(alpha: 0.12)
                          : Colors.black.withValues(alpha: 0.06),
                      width: 1,
                    ),
                  ),
                  child: const Icon(Icons.notifications_outlined, size: 20),
                ),
              ),
            ),
          ),

          // Logout Action Button (Profile tab only)
          if (_selectedTabIndex == 4)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: AppSpace.md),
                child: InkWell(
                  onTap: () => _ProfileView.showLogoutConfirmation(context),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.error.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.error.withValues(alpha: 0.2),
                        width: 1,
                      ),
                    ),
                    child: const Icon(Icons.logout_rounded, size: 19, color: AppColors.error),
                  ),
                ),
              ),
            ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            color: context.isDark
                ? Colors.white.withValues(alpha: 0.06)
                : Colors.black.withValues(alpha: 0.05),
            height: 1,
          ),
        ),
      ),
      body: _LazyIndexedStack(
        index: _selectedTabIndex,
        length: _titles.length,
        itemBuilder: _buildTab,
      ),
      bottomNavigationBar: Theme(
        data: Theme.of(context).copyWith(
          splashFactory: NoSplash.splashFactory,
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
        ),
        child: NavigationBar(
        selectedIndex: _selectedTabIndex,
        onDestinationSelected: (index) {
          HapticFeedback.selectionClick();
          _selectTab(index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: _ActiveNavIcon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.school_outlined),
            selectedIcon: _ActiveNavIcon(Icons.school_rounded),
            label: 'Classes',
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            selectedIcon: _ActiveNavIcon(Icons.assignment_rounded),
            label: 'Tests',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: _ActiveNavIcon(Icons.menu_book_rounded),
            label: 'Learning',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: _ActiveNavIcon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
        ),
      ),
    );
  }
}

class _ActiveNavIcon extends StatelessWidget {
  final IconData icon;

  const _ActiveNavIcon(this.icon);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 26,
      decoration: BoxDecoration(
        color: context.colors.primary.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, size: 22, color: AppColors.primary),
    );
  }
}

/// An [IndexedStack] that does not build a tab until it is first opened.
///
/// A plain `IndexedStack` builds all of its children straight away, so the
/// profile, classes, test series and my-learnings screens all rendered before
/// the student had seen Home. Here a tab is built the first time it is
/// selected and then kept in the tree, so its scroll position and state
/// survive a switch to another tab and back.
class _LazyIndexedStack extends StatefulWidget {
  final int index;
  final int length;
  final Widget Function(BuildContext context, int index) itemBuilder;

  const _LazyIndexedStack({
    required this.index,
    required this.length,
    required this.itemBuilder,
  });

  @override
  State<_LazyIndexedStack> createState() => _LazyIndexedStackState();
}

class _LazyIndexedStackState extends State<_LazyIndexedStack> {
  late final List<Widget?> _built = List<Widget?>.filled(widget.length, null);

  @override
  Widget build(BuildContext context) {
    // Build the tab being shown, once. Already-built tabs stay as they are,
    // and tabs never opened stay an empty box that costs nothing.
    _built[widget.index] ??= widget.itemBuilder(context, widget.index);

    return IndexedStack(
      index: widget.index,
      children: [
        for (int i = 0; i < widget.length; i++)
          _built[i] ?? const SizedBox.shrink(),
      ],
    );
  }
}

class _MyLearningsView extends StatelessWidget {
  const _MyLearningsView();

  @override
  Widget build(BuildContext context) {
    final classesController = context.watch<ClassesController>();
    final testSeriesController = context.watch<TestSeriesController>();

    final enrolledClasses = classesController.classes.where((c) => c.isEnrolled).toList();
    final attemptedTests = testSeriesController.userAttempts;

    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          TabBar(
            indicatorColor: context.colors.primary,
            indicatorWeight: 3,
            tabs: [
              Tab(text: 'Enrolled Batches (${enrolledClasses.length})'),
              Tab(text: 'Attempted Tests (${attemptedTests.length})'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                // Enrolled Classes Tab with Pull-To-Refresh
                RefreshIndicator(
                  color: context.colors.primary,
                  onRefresh: () async {
                    await Future.wait([
                      context.read<ClassesController>().fetchClasses(),
                      Future.delayed(const Duration(milliseconds: 350)),
                    ]);
                  },
                  child: enrolledClasses.isEmpty
                      ? LayoutBuilder(
                          builder: (context, constraints) => SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            child: SizedBox(
                              height: constraints.maxHeight,
                              child: const EmptyState(
                                icon: Icons.school_outlined,
                                title: 'No enrolled batches yet.',
                                message:
                                    'Enroll in any live or recorded batch from the Classes tab.',
                              ),
                            ),
                          ),
                        )
                      : ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(AppSpace.md),
                          itemCount: enrolledClasses.length,
                          separatorBuilder: (_, _) => const SizedBox(height: AppSpace.sm),
                          itemBuilder: (context, index) {
                            final item = enrolledClasses[index];
                            return AppCard(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpace.md,
                                vertical: AppSpace.sm,
                              ),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ClassDetailScreen(classId: item.id),
                                  ),
                                );
                              },
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 18,
                                    backgroundColor: context.palette.primarySoft,
                                    child: Icon(
                                      Icons.play_circle_fill_rounded,
                                      size: 20,
                                      color: context.colors.primary,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpace.md),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: context.label.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${item.educator.name} • ${item.validity}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: context.caption.copyWith(
                                            color: context.palette.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                                ],
                              ),
                            );
                          },
                        ),
                ),

                // Attempted Tests Tab with Pull-To-Refresh
                RefreshIndicator(
                  color: context.colors.primary,
                  onRefresh: () async {
                    await Future.wait([
                      context.read<TestSeriesController>().fetchTestSeries(),
                      Future.delayed(const Duration(milliseconds: 350)),
                    ]);
                  },
                  child: attemptedTests.isEmpty
                      ? LayoutBuilder(
                          builder: (context, constraints) => SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            child: SizedBox(
                              height: constraints.maxHeight,
                              child: const EmptyState(
                                icon: Icons.assignment_outlined,
                                title: 'No test history available.',
                                message:
                                    'Take any mock test to analyze your speed, accuracy, and All India Rank.',
                              ),
                            ),
                          ),
                        )
                      : ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(AppSpace.md),
                          itemCount: attemptedTests.length,
                          separatorBuilder: (_, _) => const SizedBox(height: AppSpace.sm),
                          itemBuilder: (context, index) {
                            final att = attemptedTests[index];
                            return AppCard(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpace.md,
                                vertical: AppSpace.sm,
                              ),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => TestResultScreen(result: att),
                                  ),
                                );
                              },
                              child: Row(
                                children: [
                                  const CircleAvatar(
                                    radius: 18,
                                    backgroundColor: AppColors.successLight,
                                    child: Icon(
                                      Icons.quiz_rounded,
                                      size: 18,
                                      color: AppColors.success,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpace.md),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          att.testTitle,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: context.label.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'Score: ${att.totalScore.toInt()}/${att.maxMarks} • Accuracy: ${att.accuracyPercentage}%',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: context.caption.copyWith(
                                            color: context.palette.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                                ],
                              ),
                            );
                          },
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

class _ProfileView extends StatelessWidget {
  const _ProfileView();

  static void showLogoutConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppStrings.logoutConfirmTitle),
        content: Text(AppStrings.logoutConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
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

  @override
  Widget build(BuildContext context) {
    return const StudentProfileScreen();
  }
}

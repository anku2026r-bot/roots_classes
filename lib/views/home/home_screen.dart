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
import '../widgets/app_drawer.dart';
import '../widgets/app_logo.dart';
import '../widgets/bouncing_pressable.dart';
import '../widgets/empty_state.dart';
import 'home_view.dart';
import '../profile/student_profile_screen.dart';
import '../notifications/notifications_screen.dart';
import '../counseling/academic_counseling_screen.dart';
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
    'Home',
    'Classes & Batches',
    'Test Series',
    'My Learnings',
    'My Profile',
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
        leading: IconButton(
          icon: const Icon(Icons.menu_rounded),
          tooltip: 'Open Menu',
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
        // Everything here must be able to shrink. The title Column had no
        // Expanded, so once the actions claimed their width the text ran past
        // the end of the bar and Flutter drew the overflow stripe across it.
        titleSpacing: 0,
        title: _selectedTabIndex == 0
            ? Row(
                children: [
                  const AppLogo(iconSize: 28, showTagline: false, isCompact: true),
                  const SizedBox(width: AppSpace.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Roots Classes',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.titleSmall.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'Ludhiana • Premier Institute',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.caption,
                        ),
                      ],
                    ),
                  ),
                ],
              )
            : Row(
                children: [
                  const AppLogo(iconSize: 28, showTagline: false, isCompact: true),
                  const SizedBox(width: AppSpace.sm),
                  Expanded(
                    child: Text(
                      _titles[_selectedTabIndex],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.titleSmall.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
        actions: [
          // RSAT Scholarship Badge Button
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
            child: BouncingPressable(
              onTap: () => AppNavigator.push(context, const AcademicCounselingScreen()),
              borderRadius: AppRadii.pillAll,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.sm,
                  vertical: AppSpace.xs,
                ),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
                  ),
                  borderRadius: AppRadii.pillAll,
                  boxShadow: AppShadows.glow(const Color(0xFFF59E0B)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.stars_rounded, color: Colors.white, size: 15),
                    const SizedBox(width: AppSpace.xs),
                    Text(
                      'RSAT 100%',
                      maxLines: 1,
                      style: context.caption.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpace.xs),

          // Notification Bell
          IconButton(
            tooltip: 'Announcements',
            // The red unread dot used to be painted unconditionally, over a
            // screen that has no notifications to show. It said "something is
            // waiting for you" every single launch, which was never true.
            // TODO(backend): bring it back, driven by an unread count from
            // GET /student/notifications.
            icon: const Icon(Icons.notifications_outlined, size: 22),
            onPressed: () => _showNotificationsModal(context),
          ),

          if (_selectedTabIndex == 4)
            IconButton(
              tooltip: 'Sign Out',
              icon: const Icon(Icons.logout_rounded, color: AppColors.error),
              onPressed: () => _ProfileView.showLogoutConfirmation(context),
            ),
          const SizedBox(width: AppSpace.xs),
        ],
      ),
      body: _LazyIndexedStack(
        index: _selectedTabIndex,
        length: _titles.length,
        itemBuilder: _buildTab,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTabIndex,
        onDestinationSelected: (index) {
          HapticFeedback.selectionClick();
          _selectTab(index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded, color: AppColors.primary),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.school_outlined),
            selectedIcon: Icon(Icons.school_rounded, color: AppColors.primary),
            label: 'Classes',
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            selectedIcon: Icon(Icons.assignment_rounded, color: AppColors.primary),
            label: 'Test Series',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book_rounded, color: AppColors.primary),
            label: 'My Learnings',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded, color: AppColors.primary),
            label: 'Profile',
          ),
        ],
      ),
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
                          padding: const EdgeInsets.all(AppSpace.lg),
                          itemCount: enrolledClasses.length,
                          separatorBuilder: (_, _) => const SizedBox(height: AppSpace.md),
                          itemBuilder: (context, index) {
                            final item = enrolledClasses[index];
                            return Card(
                              child: ListTile(
                                contentPadding: const EdgeInsets.all(AppSpace.md),
                                leading: CircleAvatar(
                                  backgroundColor: context.palette.primarySoft,
                                  child: Icon(
                                    Icons.play_circle_fill_rounded,
                                    color: context.colors.primary,
                                  ),
                                ),
                                title: Text(item.title),
                                subtitle: Text(
                                  '${item.educator.name} • ${item.validity}',
                                ),
                                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ClassDetailScreen(classId: item.id),
                                    ),
                                  );
                                },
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
                          padding: const EdgeInsets.all(AppSpace.lg),
                          itemCount: attemptedTests.length,
                          separatorBuilder: (_, _) => const SizedBox(height: AppSpace.md),
                          itemBuilder: (context, index) {
                            final att = attemptedTests[index];
                            return Card(
                              child: ListTile(
                                contentPadding: const EdgeInsets.all(AppSpace.md),
                                leading: const CircleAvatar(
                                  backgroundColor: AppColors.successLight,
                                  child: Icon(Icons.quiz_rounded, color: AppColors.success),
                                ),
                                title: Text(att.testTitle),
                                subtitle: Text(
                                  'Score: ${att.totalScore.toInt()}/${att.maxMarks} • Accuracy: ${att.accuracyPercentage}%',
                                ),
                                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => TestResultScreen(result: att),
                                    ),
                                  );
                                },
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

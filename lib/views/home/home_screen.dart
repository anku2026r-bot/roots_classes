import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../classes/classes_screen.dart';
import '../test_series/test_series_screen.dart';
import 'package:flutter/services.dart';
import '../widgets/app_drawer.dart';
import '../widgets/app_logo.dart';
import 'home_view.dart';
import 'my_learning_view.dart';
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
        return HomeView(onNavigateTab: _selectTab);
      case 1:
        return const ClassesScreen();
      case 2:
        return const TestSeriesScreen();
      case 3:
        return MyLearningView(onNavigateTab: _selectTab);
      default:
        return const _ProfileView();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isHome = _selectedTabIndex == 0;
    // Back on any other tab returns to Home first; back on Home closes the app.
    return PopScope(
      canPop: isHome,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _selectTab(0);
      },
      child: Scaffold(
        key: _scaffoldKey,
        // Home only: the other tabs have neither the button nor the edge swipe.
        drawer: isHome ? AppDrawer(onNavigateTab: _selectTab) : null,
        appBar: AppBar(
          elevation: 0,
          scrolledUnderElevation: 0,
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          leading: isHome
              ? IconButton(
                  tooltip: 'Menu',
                  icon: const Icon(Icons.menu_rounded),
                  onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                )
              : null,
          titleSpacing: isHome ? AppSpace.xs : AppSpace.lg,
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isHome) ...[
                const AppLogo(iconSize: 28, showTagline: false, isCompact: true),
                const SizedBox(width: AppSpace.sm),
              ],
              Text(
                _titles[_selectedTabIndex],
                style: context.title.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: 'Notifications',
              icon: const Icon(Icons.notifications_outlined),
              onPressed: () => _showNotificationsModal(context),
            ),
            const SizedBox(width: AppSpace.xs),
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
      width: 40,
      height: 24,
      decoration: BoxDecoration(
        color: context.colors.primary.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, size: 20, color: AppColors.primary),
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

class _ProfileView extends StatelessWidget {
  const _ProfileView();

  @override
  Widget build(BuildContext context) {
    return const StudentProfileScreen();
  }
}

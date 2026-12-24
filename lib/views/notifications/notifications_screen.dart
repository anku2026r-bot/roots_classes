import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/home_controller.dart';
import '../../controllers/test_series_controller.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/app_navigator.dart';
import '../../models/app_notification_model.dart';
import '../counseling/academic_counseling_screen.dart';
import '../test_series/test_detail_screen.dart';
import '../widgets/app_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/skeleton_loader.dart';

/// New tests and batches announced by Roots Classes.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  Future<void> _refresh() => context.read<HomeController>().fetchNotifications();

  static String _ago(DateTime time) {
    final d = DateTime.now().difference(time);
    String unit(int n, String one) => '$n $one${n == 1 ? '' : 's'} ago';
    if (d.inMinutes < 1) return 'Just now';
    if (d.inHours < 1) return unit(d.inMinutes, 'minute');
    if (d.inDays < 1) return unit(d.inHours, 'hour');
    if (d.inDays < 30) return unit(d.inDays, 'day');
    if (d.inDays < 365) return unit(d.inDays ~/ 30, 'month');
    return unit(d.inDays ~/ 365, 'year');
  }

  @override
  Widget build(BuildContext context) {
    final home = context.watch<HomeController>();
    final tests = context.watch<TestSeriesController>();
    // A test this release does not list cannot be opened, so it is not
    // announced either.
    final items = home.notifications
        ?.where((n) =>
            n.type != 'test' ||
            tests.testSeriesList.any((t) => t.id == n.targetId))
        .toList();

    final Widget body;
    if (items == null) {
      body = home.notificationsFailed
          ? EmptyState(
              icon: Icons.cloud_off_rounded,
              title: 'Notifications could not be loaded',
              isError: true,
              actionLabel: 'Try again',
              onAction: _refresh,
            )
          : const SkeletonList();
    } else if (items.isEmpty) {
      body = const EmptyState(
        icon: Icons.notifications_none_rounded,
        title: 'Nothing new',
        message: 'New tests and batches will be announced here.',
      );
    } else {
      body = ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpace.lg),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpace.md),
        itemBuilder: (context, i) => _tile(context, items[i]),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: RefreshIndicator(onRefresh: _refresh, child: body),
    );
  }

  Widget _tile(BuildContext context, AppNotificationModel item) {
    final isTest = item.type == 'test';
    final title = item.title.replaceFirst('New Test Available: ', '');
    return AppCard(
      radius: AppRadii.lg,
      padding: const EdgeInsets.all(AppSpace.md),
      onTap: () => AppNavigator.push(
        context,
        isTest
            ? TestDetailScreen(testSeriesId: item.targetId)
            : AcademicCounselingScreen(
                topic: title.replaceFirst(' Starting Soon', ''),
              ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppIconTile(
            icon: isTest ? Icons.assignment_rounded : Icons.groups_rounded,
            color: isTest ? const Color(0xFFD97706) : context.colors.primary,
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isTest ? 'New test' : 'New batch',
                  style: context.caption.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: AppSpace.xxs),
                Text(
                  title,
                  style: context.label.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: AppSpace.xs),
                Text(_ago(item.createdAt), style: context.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

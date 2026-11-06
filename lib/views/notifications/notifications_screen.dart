import 'package:flutter/material.dart';
import '../../core/utils/app_navigator.dart';
import '../widgets/empty_state.dart';

/// Notifications.
///
/// This screen used to hold four notices written into the file by hand, with
/// their times as plain strings: 'Just now', '2 hours ago', 'Yesterday',
/// '2 days ago'. Because they were strings and not dates, the top notice said
/// "Just now" on every open, months after the build - and one of them
/// announced a live doubt session "today at 6:00 PM" that was never scheduled
/// and that a student could have waited up for. "Mark all as read" ticked the
/// list in memory and forgot it the moment the screen closed.
///
/// All four are gone. Nothing is delivered to the app yet, so the screen says
/// so instead of showing announcements nobody made.
///
/// TODO(backend): notifications have to come from the server. The app needs
/// `GET /student/notifications` (id, title, body, category, a real ISO-8601
/// `createdAt` to format on the phone, and a read flag) plus
/// `POST /student/notifications/mark-read` for the read state to survive
/// closing the screen. Add both to `ApiConstants` and fetch them through a
/// service in `lib/services/`. Format the time from `createdAt` - never store
/// a human-readable string like "2 hours ago", which is what froze the old
/// list. The category filter and "mark all as read" should come back with that
/// data, not before it. The red dot on the home screen's bell
/// (`lib/views/home/home_screen.dart`) is also hardcoded and should be driven
/// by the unread count from this route.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => AppNavigator.pop(context),
        ),
      ),
      body: const SafeArea(
        child: EmptyState(
          icon: Icons.notifications_none_rounded,
          title: 'No notifications',
          message: 'The app cannot receive announcements from Roots Classes '
              'yet. Batch news and test dates are shared at the centre and on '
              'WhatsApp.',
        ),
      ),
    );
  }
}

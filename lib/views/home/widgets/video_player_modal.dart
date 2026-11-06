import 'package:flutter/material.dart';
import '../../../core/utils/app_navigator.dart';
import '../../../models/educational_video_model.dart';
import '../../videos/video_lecture_screen.dart';

/// Opens a lecture page.
///
/// The name is historical. This was once a bottom-sheet player, and the sheet's
/// 450-line body - a simulated seek bar, a speed switcher, a mute button, all
/// over silence - sat in this file long after `show()` stopped using it:
/// `show()` pushes [VideoLectureScreen] and returns, so nothing ever built the
/// sheet. That dead body has been deleted. Callers are unchanged; this is now
/// just the one-line hop to the lecture page.
class VideoPlayerModal {
  VideoPlayerModal._();

  static void show(
    BuildContext context, {
    required EducationalVideoModel video,
    List<EducationalVideoModel> relatedVideos = const [],
  }) {
    AppNavigator.push(
      context,
      VideoLectureScreen(
        video: video,
        relatedVideos: relatedVideos,
      ),
    );
  }
}

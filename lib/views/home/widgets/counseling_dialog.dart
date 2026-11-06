import 'package:flutter/material.dart';
import '../../../core/utils/app_navigator.dart';
import '../../counseling/academic_counseling_screen.dart';

/// Opens the academic counselling page.
///
/// The name is historical. This was once a pop-up form, and the dialog's body -
/// name, phone, email, stream, and a "Request Received!" screen that promised a
/// callback nobody had been told about - sat in this file long after `show()`
/// stopped using it: `show()` pushes [AcademicCounselingScreen] and returns, so
/// nothing ever built the dialog. That dead body has been deleted. Callers are
/// unchanged; this is now just the one-line hop to the counselling page.
class CounselingDialog {
  CounselingDialog._();

  static Future<void> show(BuildContext context, {String? initialStream}) {
    return AppNavigator.push(
      context,
      AcademicCounselingScreen(initialStream: initialStream),
    );
  }
}

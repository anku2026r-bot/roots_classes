import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roots_classes/models/class_model.dart';
import 'package:roots_classes/views/enrollment/course_enrollment_screen.dart';

void main() {
  testWidgets('a free course shows no payment options', (tester) async {
    final course = ClassModel.fromJson({
      '_id': 'c1',
      'title': 'Physics Class 10th',
      'price': 0,
    });
    await tester.pumpWidget(
      MaterialApp(home: CourseEnrollmentScreen(classItem: course)),
    );

    expect(find.text('Physics Class 10th'), findsOneWidget);
    expect(find.text('Enroll for Free'), findsOneWidget);
    for (final text in ['UPI', 'Card', 'Net Banking', 'Promo Code', 'Payable', '₹', 'Live']) {
      expect(find.textContaining(text), findsNothing, reason: text);
    }
  });
}

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:roots_classes/controllers/test_series_controller.dart';
import 'package:roots_classes/core/network/api_client.dart';
import 'package:roots_classes/core/utils/validators.dart';
import 'package:roots_classes/models/test_series_model.dart';
import 'package:roots_classes/models/user_model.dart';
import 'package:roots_classes/services/session_service.dart';
import 'package:roots_classes/services/test_series_api_service.dart';
import 'package:roots_classes/views/profile/edit_profile_screen.dart';
import 'package:roots_classes/views/test_series/test_result_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _paper = TestItemModel(
  id: 't1',
  testSeriesId: 't1',
  title: 'Paper',
  durationMinutes: 0,
  totalQuestions: 3,
  totalMarks: 12,
);

void main() {
  late TestSeriesController controller;
  late int submissions;

  setUp(() async {
    SharedPreferences.setMockInitialValues({'rc_user_id': 'u1'});
    final prefs = await SharedPreferences.getInstance();
    submissions = 0;
    final api = ApiClient(
      sessionService: SessionService(prefs),
      client: MockClient((request) async {
        http.Response ok(Object body) => http.Response(jsonEncode(body), 200);
        switch (request.url.path) {
          case '/test/get_questions':
            return ok({
              'success': true,
              'data': [
                for (final id in ['q1', 'q2', 'q3'])
                  {'_id': id, 'question': 'Ask $id', 'options': ['1', '0'], 'marks': 4},
              ],
            });
          case '/result/start-test':
            return ok({'success': true});
          case '/result/get-student-results':
            return ok({'success': true, 'data': []});
        }
        submissions++;
        return ok({
          'success': true,
          'data': {'_id': 'r1', 'obtainedMarks': 4, 'totalMarks': 12, 'percentage': 33.3},
          'breakdown': [
            {'questionId': 'q1', 'selectedAnswer': 1, 'correctAnswer': 1, 'isCorrect': true, 'marksAwarded': 4},
            {'questionId': 'q2', 'selectedAnswer': 1, 'correctAnswer': 0, 'isCorrect': false, 'marksAwarded': 0},
            {'questionId': 'q3', 'selectedAnswer': null, 'correctAnswer': 0, 'isCorrect': false, 'marksAwarded': 0},
          ],
        });
      }),
    );
    controller = TestSeriesController(
      apiService: TestSeriesApiService(api, prefs),
    );
  });

  testWidgets('a marked paper shows which answers were right', (tester) async {
    final result = await tester.runAsync(() async {
      expect(await controller.startExam(_paper), isTrue);
      controller
        ..selectAnswer('q1', 1)
        ..selectAnswer('q2', 1);
      return controller.submitExam();
    });

    expect(result!.correctCount, 1);
    expect(result.incorrectCount, 1);
    expect(result.unattemptedCount, 1);

    await tester.binding.setSurfaceSize(const Size(360, 3000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(home: TestResultScreen(result: result)),
    );
    expect(find.text('Ask q2'), findsOneWidget);
    expect(find.text('Correct  +4'), findsOneWidget);
    expect(find.text('Wrong  0'), findsOneWidget);
    expect(find.text('Skipped'), findsNWidgets(2));
    expect(find.text('50%'), findsOneWidget);
    controller.dispose();
  });

  testWidgets('a paper with no time limit is not submitted by the clock',
      (tester) async {
    await tester.runAsync(() => controller.startExam(_paper));
    await tester.pump(const Duration(seconds: 5));
    expect(submissions, 0);
    expect(controller.isTimed, isFalse);
    controller.dispose();
  });

  testWidgets('edit profile finds what sign-up saved', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(
      home: EditProfileScreen(
        user: UserModel(
          id: 'u1',
          name: 'Asha',
          email: 'a@b.in',
          currentClass: '12th',
          interestedCourse: 'JEE',
          gender: 'male',
          dateofBirth: '2008-03-09T00:00:00.000Z',
          createdAt: DateTime(2026),
        ),
      ),
    ));
    for (final text in ['12th', 'JEE', 'Male', '9/3/2008']) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
  });

  test('ordinary emails and Indian names are accepted', () {
    for (final e in ['a.b@my-school.co.in', 'x_1+y@gmail.com']) {
      expect(Validators.validateEmail(e), isNull, reason: e);
    }
    for (final e in ['a@b', 'a b@c.in', '@c.in', 'a@c..in']) {
      expect(Validators.validateEmail(e), isNotNull, reason: e);
    }
    expect(Validators.validateFullName('आशा देवी'), isNull);
    expect(Validators.validateFullName('R2D2'), isNotNull);
  });
}

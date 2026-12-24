import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:roots_classes/controllers/test_series_controller.dart';
import 'package:roots_classes/models/question_model.dart';
import 'package:roots_classes/models/test_attempt_model.dart';
import 'package:roots_classes/models/test_series_model.dart';
import 'package:roots_classes/services/test_series_api_service.dart';
import 'package:roots_classes/views/test_series/test_attempt_screen.dart';
import 'package:roots_classes/views/test_series/test_result_screen.dart';

class _FakeApi implements TestSeriesApiService {
  _FakeApi({this.fails = false});

  final bool fails;
  int submissions = 0;

  @override
  Future<void> startTest(String testId) async {}

  @override
  Future<List<QuestionModel>> getTestQuestions(String testId) async => [
        QuestionModel.fromJson({
          '_id': 'q1',
          'question': 'What is 2 + 2?',
          'options': ['3', '4'],
        }),
      ];

  @override
  Future<List<TestResultModel>> getUserTestAttempts() async => [];

  @override
  Future<TestResultModel> submitTest({
    required String testId,
    required String testTitle,
    required Map<String, int> answers,
    required int totalQuestions,
    required int timeTakenSeconds,
    List<QuestionModel> questions = const [],
  }) async {
    submissions++;
    if (fails) throw Exception('offline');
    return TestResultModel.fromJson(
        {'attemptId': 'a1', 'testId': testId, 'testTitle': testTitle});
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<TestSeriesController> _openExam(WidgetTester tester, _FakeApi api) async {
  final controller = TestSeriesController(
    apiService: api,
    clock: tester.binding.clock.now,
  );
  addTearDown(controller.dispose);
  await controller.startExam(const TestItemModel(
    id: 't1',
    testSeriesId: 't1',
    title: 'Paper',
    durationMinutes: 1,
    totalQuestions: 1,
    totalMarks: 4,
  ));
  await tester.pumpWidget(ChangeNotifierProvider.value(
    value: controller,
    child: const MaterialApp(home: TestAttemptScreen()),
  ));
  return controller;
}

void main() {
  testWidgets('running out of time submits once and shows the result',
      (tester) async {
    final api = _FakeApi();
    await _openExam(tester, api);

    // Leave the confirmation dialog open while the clock runs out.
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Leave the test?'), findsOneWidget);

    await tester.pump(const Duration(seconds: 60));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(api.submissions, equals(1));
    expect(find.byType(TestResultScreen), findsOneWidget);
    expect(find.text('Leave the test?'), findsNothing);
  });

  testWidgets('a failed submission says so and can be sent again',
      (tester) async {
    final api = _FakeApi(fails: true);
    await _openExam(tester, api);

    await tester.pump(const Duration(seconds: 60));
    await tester.pump(const Duration(seconds: 1));

    expect(find.textContaining('not submitted'), findsOneWidget);
    expect(find.byType(TestAttemptScreen), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Submit'));
    await tester.pump(const Duration(seconds: 1));
    expect(api.submissions, equals(2));
  });
}

import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:roots_classes/controllers/classes_controller.dart';
import 'package:roots_classes/core/network/api_client.dart';
import 'package:roots_classes/models/app_notification_model.dart';
import 'package:roots_classes/services/auth_service.dart';
import 'package:roots_classes/services/classes_api_service.dart';
import 'package:roots_classes/services/session_service.dart';
import 'package:roots_classes/services/test_series_api_service.dart';
import 'package:roots_classes/views/classes/class_detail_screen.dart';
import 'package:roots_classes/views/widgets/course_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, dynamic> _course(String id, String category, {num price = 0}) => {
      '_id': id,
      'title': 'Course $id',
      'description': 'About $id',
      'category': {'name': category},
      'price': price,
      'modules': [
        {
          'chapters': [
            {
              'topics': [
                {'_id': '${id}1', 'title': 'One', 'videoUrl': 'https://youtu.be/aaaaaaaaaaa'},
                {'_id': '${id}2', 'title': 'Two', 'videoUrl': 'https://youtu.be/bbbbbbbbbbb'},
              ],
            },
          ],
        },
      ],
    };

void main() {
  late SharedPreferences prefs;
  late SessionService session;
  late List<http.Request> requests;
  late Set<String> onServer;
  late bool enrollWorks;
  late bool myCoursesWork;

  /// Holds the course list back until completed.
  Completer<void>? slowList;

  setUp(() async {
    SharedPreferences.setMockInitialValues({'rc_user_id': 'u1'});
    prefs = await SharedPreferences.getInstance();
    session = SessionService(prefs);
    requests = [];
    onServer = {};
    enrollWorks = true;
    myCoursesWork = true;
    slowList = null;
  });

  ApiClient client() => ApiClient(
        sessionService: session,
        client: MockClient((request) async {
          requests.add(request);
          http.Response ok(Object body) => http.Response(jsonEncode(body), 200);
          switch (request.url.path) {
            case '/course/get-approved-course':
              await slowList?.future;
              return ok({
                'success': true,
                'data': [
                  _course('a', 'Science'),
                  _course('b', 'Mathmatics'),
                  _course('c', 'English', price: 500),
                ],
              });
            case '/payment/get-my-course':
              if (!myCoursesWork) return http.Response('{}', 500);
              return ok({
                'success': true,
                'data': [
                  for (final id in onServer) {'course': {'_id': id}},
                ],
              });
            case '/student/enroll-course':
              if (!enrollWorks) return http.Response('{"message":"Server down"}', 500);
              onServer.add(jsonDecode(request.body)['courseId'] as String);
              return ok({'success': true});
          }
          return http.Response('{}', 404);
        }),
      );

  ClassesController controller() =>
      ClassesController(apiService: ClassesApiService(client(), prefs));

  test('categories come from the courses, and filtering keeps the full list',
      () async {
    onServer = {'a'};
    final c = controller();
    await c.fetchClasses();

    expect(c.classes.map((x) => x.id), ['a', 'b']); // the paid one is hidden
    expect(c.categories, ['All', 'Science', 'Mathematics']);

    c.setCategory('Mathematics');
    expect(c.visibleClasses.map((x) => x.id), ['b']);
    expect(c.enrolledClasses.map((x) => x.id), ['a']);
    expect(c.byId('a'), isNotNull);

    c.setSearchQuery('nothing like this');
    expect(c.visibleClasses, isEmpty);
    expect(c.enrolledClasses, hasLength(1));
  });

  test('enrolling while the list is loading is not undone by it', () async {
    final c = controller();
    await c.fetchClasses();

    slowList = Completer();
    final refresh = c.fetchClasses();
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(await c.enrollFree('b'), isNull);
    slowList!.complete();
    await refresh;

    expect(c.byId('b')!.isEnrolled, isTrue);
    final reopened = controller();
    await reopened.fetchClasses();
    expect(reopened.byId('b')!.isEnrolled, isTrue);
  });

  test('a joined course never goes back to Enroll when the server fails',
      () async {
    // Never loaded on this phone: ask to try again rather than guess.
    myCoursesWork = false;
    final fresh = controller();
    await fresh.fetchClasses();
    expect(fresh.classes, isEmpty);
    expect(fresh.errorMessage, isNotNull);

    // Loaded once: the last known list is used.
    myCoursesWork = true;
    onServer = {'a'};
    await controller().fetchClasses();
    myCoursesWork = false;
    final c = controller();
    await c.fetchClasses();
    expect(c.byId('a')!.isEnrolled, isTrue);
  });

  test('enrolling is saved on the server and survives a new phone', () async {
    final c = controller();
    await c.fetchClasses();
    expect(await c.enrollFree('b'), isNull);
    expect(c.byId('b')!.isEnrolled, isTrue);

    final sent = requests.singleWhere((r) => r.url.path == '/student/enroll-course');
    expect(jsonDecode(sent.body),
        {'studentId': 'u1', 'courseId': 'b', 'status': 'success'});

    await prefs.clear();
    await prefs.setString('rc_user_id', 'u1');
    final other = controller();
    await other.fetchClasses();
    expect(other.byId('b')!.isEnrolled, isTrue);
  });

  test('a failed enrolment says so and enrols nobody', () async {
    enrollWorks = false;
    final c = controller();
    await c.fetchClasses();
    expect(await c.enrollFree('b'), isNotNull);
    expect(c.byId('b')!.isEnrolled, isFalse);
  });

  test('the next student on the phone does not get the last one\'s courses',
      () async {
    final c = controller();
    await c.fetchClasses();
    await c.enrollFree('b');

    onServer = {};
    await prefs.setString('rc_user_id', 'u2');
    c.reset();
    expect(c.classes, isEmpty);
    await c.fetchClasses();
    expect(c.enrolledClasses, isEmpty);
  });

  test('with no internet nothing pretends to have worked', () async {
    final offline = ApiClient(
      sessionService: session,
      client: MockClient((_) async => throw http.ClientException('offline')),
    );
    final auth = ApiAuthService(offline, prefs, session);
    final results = [
      await auth.signUp(name: 'A', email: 'a@b.in', password: 'secret1'),
      await auth.login(email: 'a@b.in', password: 'secret1', rememberMe: true),
      await auth.sendOtp('a@b.in'),
      await auth.verifyOtp(email: 'a@b.in', otp: '123456'),
      await auth.resetPassword(
          email: 'a@b.in', newPassword: 'x1234567', confirmPassword: 'x1234567'),
    ];
    for (final r in results) {
      expect(r.isSuccess, isFalse);
      expect(r.message, contains('internet'));
    }

    final c = ClassesController(apiService: ClassesApiService(offline, prefs));
    await c.fetchClasses();
    expect(c.errorMessage, contains('internet'));
    expect(c.isLoading, isFalse);
  });

  test('test results come back from the server on a new phone', () async {
    final api = ApiClient(
      sessionService: session,
      client: MockClient((_) async => http.Response(
            jsonEncode({
              'success': true,
              'data': [
                {
                  '_id': 'r1',
                  'testId': {'_id': 't1', 'title': 'Mock', 'totalQuestions': 10},
                  'obtainedMarks': 12.5,
                  'totalMarks': 40,
                  'percentage': 31.25,
                  'isCompleted': true,
                  'answers': [
                    {'selectedAnswer': 1},
                    {'selectedAnswer': null},
                  ],
                  'attemptDate': '2026-10-01T10:00:00.000Z',
                },
                {'_id': 'r2', 'testId': {'_id': 't2'}, 'isCompleted': false},
                {'_id': 'r3', 'testId': null},
              ],
            }),
            200,
          )),
    );
    final attempts =
        await TestSeriesApiService(api, prefs).getUserTestAttempts();
    expect(attempts, hasLength(1));
    expect(attempts.single.testTitle, 'Mock');
    expect(attempts.single.totalScore, 12.5);
    expect(attempts.single.attemptedCount, 1);
  });

  test('only notifications about real records are shown', () {
    Map<String, dynamic> n(String id) =>
        {'id': id, 'title': 't', 'createdAt': '2026-10-16T11:50:49.942Z'};
    expect(AppNotificationModel.fromJson(n('rsat-scholarship-2026')), isNull);
    final test = AppNotificationModel.fromJson(n('test-6ad20f99324476afdac3cdfa'))!;
    expect(test.type, 'test');
    expect(test.targetId, '6ad20f99324476afdac3cdfa');
  });

  for (final width in [320.0, 360.0, 412.0]) {
    testWidgets('card and course page fit a ${width.toInt()} px phone',
        (tester) async {
      tester.view.physicalSize = Size(width, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final c = controller();
      await tester.runAsync(c.fetchClasses);
      Widget app(Widget home) => ChangeNotifierProvider.value(
            value: c,
            child: MaterialApp(
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: const TextScaler.linear(1.3)),
                child: child!,
              ),
              home: home,
            ),
          );

      await tester.pumpWidget(app(Scaffold(
        body: ListView(children: [
          SizedBox(width: 200, child: CourseCard(course: c.classes.first)),
        ]),
      )));
      final art = tester.getSize(find.byType(CourseThumbnail));
      expect(art.width / art.height, closeTo(16 / 9, 0.01));
      expect(find.text('Enroll'), findsOneWidget);

      await tester.pumpWidget(app(Scaffold(
        body: ListView(children: [
          CourseRow(course: c.classes.first, showAction: true),
        ]),
      )));
      expect(find.text('Enroll'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(app(const ClassDetailScreen(classId: 'a')));
      await tester.pumpAndSettle();
      expect(find.text('Enroll for free'), findsOneWidget);

      await tester.runAsync(() async {
        await tester.tap(find.text('Enroll for free'));
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pumpAndSettle();
      expect(find.text('Start learning'), findsOneWidget);
      expect(find.text('One'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}

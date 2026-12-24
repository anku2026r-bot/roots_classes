import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:roots_classes/controllers/auth_controller.dart';
import 'package:roots_classes/core/network/api_client.dart';
import 'package:roots_classes/services/auth_service.dart';
import 'package:roots_classes/services/session_service.dart';
import 'package:roots_classes/views/profile/delete_account_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences prefs;
  late List<http.Request> requests;

  Future<ApiAuthService> serviceReplying(int status, Map<String, dynamic> body) async {
    SharedPreferences.setMockInitialValues({'rc_user_test_attempts_db': '[]'});
    prefs = await SharedPreferences.getInstance();
    final session = SessionService(prefs);
    await session.saveSession(
        token: 'tok', userId: 'u1', rememberMe: true, email: 'a@b.in');
    requests = [];
    final client = ApiClient(
      sessionService: session,
      client: MockClient((request) async {
        requests.add(request);
        return http.Response(jsonEncode(body), status);
      }),
    );
    return ApiAuthService(client, prefs, session);
  }

  test('deleting sends the token and clears everything on the phone', () async {
    final service = await serviceReplying(200, {'success': true});
    final result = await service.deleteAccount();

    expect(result.isSuccess, isTrue);
    expect(requests.single.method, equals('DELETE'));
    expect(requests.single.url.path, equals('/student/delete-account'));
    expect(requests.single.headers['Authorization'], equals('Bearer tok'));
    expect(prefs.getKeys(), isEmpty);
  });

  test('a refused delete keeps the student signed in and says why', () async {
    final service = await serviceReplying(401, {'message': 'Invalid token'});
    final result = await service.deleteAccount();

    expect(result.isSuccess, isFalse);
    expect(result.message, contains('expired'));
    expect(prefs.getString('rc_session_token'), equals('tok'));
  });

  testWidgets('the button works only after typing DELETE', (tester) async {
    final service = await serviceReplying(500, {'message': 'x'});
    await tester.pumpWidget(ChangeNotifierProvider(
      create: (_) => AuthController(authService: service, sessionService: SessionService(prefs)),
      child: const MaterialApp(home: DeleteAccountScreen()),
    ));

    final button = find.widgetWithText(ElevatedButton, 'Delete My Account');
    expect(tester.widget<ElevatedButton>(button).onPressed, isNull);

    await tester.enterText(find.byType(TextField), 'DELETE');
    await tester.pump();
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();

    expect(requests.where((r) => r.method == 'DELETE'), hasLength(1));
    expect(find.textContaining('Could not delete'), findsOneWidget);
  });
}

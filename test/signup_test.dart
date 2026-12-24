import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:roots_classes/core/network/api_client.dart';
import 'package:roots_classes/services/auth_service.dart';
import 'package:roots_classes/services/session_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('sign-up sends only what the student entered', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final session = SessionService(prefs);
    late Map<String, dynamic> sent;
    final client = ApiClient(
      sessionService: session,
      client: MockClient((request) async {
        sent = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(
          jsonEncode({
            'success': true,
            'token': 't',
            'user': {'_id': 'u1', 'fullName': 'A B', 'email': 'a@b.in'},
          }),
          201,
        );
      }),
    );

    final result = await ApiAuthService(client, prefs, session).signUp(
      name: 'A B',
      email: 'A@b.in',
      password: 'secret1',
      phone: '9812345670',
      currentClass: '12th',
      interestedCourse: 'JEE',
    );

    expect(result.isSuccess, isTrue);
    expect(sent, {
      'fullName': 'A B',
      'email': 'a@b.in',
      'password': 'secret1',
      'phone': '9812345670',
      'currentClass': '12th',
      'interestedCourse': 'JEE',
    });
  });
}

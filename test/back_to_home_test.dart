import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:roots_classes/controllers/auth_controller.dart';
import 'package:roots_classes/controllers/classes_controller.dart';
import 'package:roots_classes/controllers/home_controller.dart';
import 'package:roots_classes/controllers/test_series_controller.dart';
import 'package:roots_classes/core/network/api_client.dart';
import 'package:roots_classes/services/auth_service.dart';
import 'package:roots_classes/services/classes_api_service.dart';
import 'package:roots_classes/services/home_api_service.dart';
import 'package:roots_classes/services/session_service.dart';
import 'package:roots_classes/services/test_series_api_service.dart';
import 'package:roots_classes/views/home/home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('back goes to Home first, and only then closes the app', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final session = SessionService(prefs);
    final api = ApiClient(
      sessionService: session,
      client: MockClient((_) async => http.Response('{"data":[]}', 200)),
    );
    var closed = 0;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'SystemNavigator.pop') closed++;
        return null;
      },
    );

    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthController(
            authService: ApiAuthService(api, prefs, session),
            sessionService: session,
          ),
        ),
        ChangeNotifierProvider(create: (_) => HomeController(homeApiService: HomeApiService(api))),
        ChangeNotifierProvider(
          create: (_) => ClassesController(apiService: ClassesApiService(api, prefs)),
        ),
        ChangeNotifierProvider(
          create: (_) => TestSeriesController(apiService: TestSeriesApiService(api, prefs)),
        ),
      ],
      child: const MaterialApp(home: HomeScreen()),
    ));
    await tester.pump(const Duration(seconds: 1));

    int tab() => tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex;
    Future<void> back() async {
      await tester.binding.handlePopRoute();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }

    for (final (i, label) in ['Classes', 'Tests', 'Learning', 'Profile'].indexed) {
      await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text(label)));
      await tester.pump(const Duration(seconds: 1));
      expect(tab(), i + 1);
      expect(find.byTooltip('Menu'), findsNothing);
      await back();
      expect(tab(), 0, reason: label);
      expect(closed, 0, reason: label);
    }

    // An open drawer closes first, without leaving the app.
    await tester.tap(find.byTooltip('Menu'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(Drawer), findsOneWidget);
    await back();
    expect(find.byType(Drawer), findsNothing);
    expect(closed, 0);

    await back();
    expect(closed, 1);
  });
}

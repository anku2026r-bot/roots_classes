import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/constants/app_strings.dart';
import 'core/network/api_client.dart';
import 'core/network/api_constants.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/app_logger.dart';
import 'controllers/auth_controller.dart';
import 'controllers/classes_controller.dart';
import 'controllers/test_series_controller.dart';
import 'services/auth_service.dart';
import 'services/classes_api_service.dart';
import 'services/session_service.dart';
import 'services/test_series_api_service.dart';
import 'views/splash/splash_screen.dart';

import 'controllers/home_controller.dart';
import 'services/home_api_service.dart';

import 'services/admin_service.dart';
import 'services/course_service.dart';
import 'services/payment_service.dart';
import 'services/test_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AppLogger.printStartupBanner();
  AppLogger.i('🚀 Starting Roots Classes Application...', tag: 'STARTUP');

  // Initialize persistent services
  final prefs = await SharedPreferences.getInstance();
  final sessionService = SessionService(prefs);
  AppLogger.i('💾 SharedPreferences & SessionService initialized', tag: 'STARTUP');

  // Initialize API client & feature services (Non-Firebase, API-driven)
  final apiClient = ApiClient(sessionService: sessionService);
  final authService = ApiAuthService(apiClient, prefs, sessionService);
  final classesApiService = ClassesApiService(apiClient, prefs);
  final testSeriesApiService = TestSeriesApiService(apiClient, prefs);
  final homeApiService = HomeApiService(apiClient);

  // New Backend Services mapping to Backend API Guide
  final courseService = CourseService(apiClient, prefs);
  final testService = TestService(apiClient);
  final paymentService = PaymentService(apiClient);
  final adminService = AdminService(apiClient, sessionService);

  AppLogger.i('🌐 ApiClient initialized with Base URL: ${ApiConstants.baseUrl}', tag: 'NETWORK');

  // Initialize ViewModels
  final authController = AuthController(
    authService: authService,
    sessionService: sessionService,
  );
  final classesController = ClassesController(apiService: classesApiService);
  final testSeriesController = TestSeriesController(apiService: testSeriesApiService);
  final homeController = HomeController(homeApiService: homeApiService);

  // One student's courses and results must not stay on screen for the next
  // person who signs in on this phone.
  String? studentId;
  authController.addListener(() {
    final id = authController.currentUser?.id;
    if (id == studentId) return;
    studentId = id;
    classesController.reset();
    testSeriesController.reset();
    if (id != null) {
      classesController.fetchClasses();
      testSeriesController.fetchTestSeries();
    }
  });

  // Initialize session state / check auto-login
  await authController.initialize();

  runApp(
    MultiProvider(
      providers: [
        Provider<ApiClient>.value(value: apiClient),
        Provider<SessionService>.value(value: sessionService),
        Provider<SharedPreferences>.value(value: prefs),
        Provider<AuthService>.value(value: authService),
        Provider<CourseService>.value(value: courseService),
        Provider<TestService>.value(value: testService),
        Provider<PaymentService>.value(value: paymentService),
        Provider<AdminService>.value(value: adminService),
        ChangeNotifierProvider<AuthController>.value(value: authController),
        ChangeNotifierProvider<HomeController>.value(value: homeController),
        ChangeNotifierProvider<ClassesController>.value(value: classesController),
        ChangeNotifierProvider<TestSeriesController>.value(value: testSeriesController),
      ],
      child: const RootsClassesApp(),
    ),
  );
}

class RootsClassesApp extends StatelessWidget {
  const RootsClassesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      // Dark mode now follows the phone's own setting. The dark theme and the
      // per-screen dark colours were already written - they were simply
      // unreachable while this was pinned to light.
      themeMode: ThemeMode.system,
      home: const SplashScreen(),
      builder: (context, child) {
        // Respect the student's font-size setting, but cap it. Several cards
        // have a fixed height, so an unbounded scale pushes text out of them.
        final scale = MediaQuery.textScalerOf(context).clamp(
          minScaleFactor: 0.9,
          maxScaleFactor: 1.3,
        );
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: scale),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}

class ApiConstants {
  ApiConstants._();

  /// Live backend, the same one the rootsclasses.in website uses.
  static const String liveBackendUrl = 'https://rootsclasess.vercel.app';

  /// Base URL for the backend server.
  ///
  /// Release builds can pass a custom address or default to the live backend.
  static const String _compiledBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: liveBackendUrl,
  );

  /// True when the app was built without a real backend address.
  static bool get isUsingLocalDevServer =>
      _baseUrl.contains('localhost') || _baseUrl.contains('127.0.0.1');

  static String _normalize(String url) {
    var trimmed = url.trim();
    if (trimmed.isEmpty) return liveBackendUrl;
    if (trimmed.endsWith('/')) {
      trimmed = trimmed.substring(0, trimmed.length - 1);
    }
    // rootsclasses.in serves the website, not the API.
    if (trimmed == 'https://rootsclasses.in' ||
        trimmed == 'https://www.rootsclasses.in' ||
        trimmed == 'http://rootsclasses.in' ||
        trimmed == 'http://www.rootsclasses.in') {
      trimmed = liveBackendUrl;
    }
    return trimmed;
  }

  static String _baseUrl = _normalize(_compiledBaseUrl);

  static String get baseUrl => _baseUrl;

  static set baseUrl(String value) {
    final normalized = _normalize(value);
    if (normalized.isEmpty) return;
    _baseUrl = normalized;
  }

  /// Request timeouts. These are the whole budget for a request, so they have
  /// to survive a cold TLS handshake on Indian mobile data - 3 seconds did not.
  static const Duration connectTimeout = Duration(seconds: 20);
  static const Duration receiveTimeout = Duration(seconds: 50);

  // ==========================================
  // 1. Authentication & Student Endpoints (7)
  // ==========================================
  static const String studentRegister = '/student/register';
  static const String studentLogin = '/student/login';
  static const String studentGoogleAuth = '/student/google-auth';
  static const String studentSendOtp = '/student/send-otp';
  static const String studentVerifyOtp = '/student/verify-otp';
  static const String studentResetPassword = '/student/reset-password';
  static const String studentGetProfile = '/student/get-student';
  static const String studentEditProfile = '/student/edit-profile-details';
  static const String studentEnrollCourse = '/student/enroll-course';
  static const String studentNotifications = '/student/notifications';
  static const String studentResults = '/result/get-student-results';

  /// DELETE. Removes the signed-in student, identified by the login token.
  static const String studentDeleteAccount = '/student/delete-account';

  /// NOTE: this route still has to be built on the backend. Until it exists,
  /// changing a password fails with a clear message instead of pretending.
  static const String studentChangePassword = '/student/change-password';

  // ==========================================
  // 2. Admin Endpoints (2)
  // ==========================================
  static const String adminLogin = '/admin/admin-login';
  static const String adminGetAllStudents = '/admin/getall_student';

  // ==========================================
  // 3. Courses Endpoints (2)
  // ==========================================
  static const String coursesApproved = '/course/get-approved-course';
  static const String courseDetailsById = '/course/get-course-by-id';

  // ==========================================
  // 4. Tests & Results Endpoints (3)
  // ==========================================
  static const String testsPublished = '/test/get_isPublish';
  static const String testQuestionsByTest = '/test/get_questions';
  static const String testStartSession = '/result/start-test';
  static const String testSubmitAndScore = '/result/submit_test';

  // ==========================================
  // 5. Payments & Purchases Endpoints (4)
  // ==========================================
  static const String paymentCreateOrder = '/payment/create-payment';
  static const String paymentVerify = '/payment/verify-payment';
  static const String paymentMyCourses = '/payment/get-my-course';
  static const String paymentPurchasedTests = '/payment/get-purchased-tests';

  /// Coupon codes must be checked on the server, never in the app.
  /// NOTE: this route still has to be built on the backend. Until it exists
  /// every coupon is refused, which is the safe direction to fail in.
  static const String paymentValidateCoupon = '/payment/validate-coupon';

  // ==========================================
  // Legacy / UI Support Endpoints
  // ==========================================
  static const String classes = '/classes';
  static const String classDetails = '/classes/{id}';
  static const String enrollClass = '/classes/{id}/enroll';
  static const String testSeries = '/test-series';
  static const String testSeriesDetails = '/test-series/{id}';
  static const String testDetails = '/tests/{id}';
  static const String submitTest = '/tests/{id}/submit';
  static const String testResult = '/tests/{id}/result/{attemptId}';
  static const String testAttempts = '/user/test-attempts';
  static const String userEnrollments = '/user/enrollments';
  static const String homeBanners = '/slider/get_slider';
  static const String teamMembers = '/faculty/get';

}

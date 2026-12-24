import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/session_service.dart';

class AuthController extends ChangeNotifier {
  final AuthService _authService;
  final SessionService _sessionService;

  AuthController({
    required AuthService authService,
    required SessionService sessionService,
  }) : _authService = authService,
       _sessionService = sessionService;

  UserModel? _currentUser;
  bool _isLoading = false;
  bool _isCheckingSession = true;
  String? _errorMessage;
  String? _successMessage;
  bool _rememberMe = false;
  String _rememberedEmail = '';

  Timer? _resetCooldownTimer;

  /// Resend countdowns, deliberately kept OUT of this controller's
  /// notifyListeners cycle.
  ///
  /// They used to tick with `notifyListeners()` once a second for a full
  /// minute, which rebuilt every screen watching AuthController - including
  /// the profile screen parked in the tab stack behind the current route.
  /// Only the resend button listens to these, via a ValueListenableBuilder.
  final ValueNotifier<int> resetCooldownNotifier = ValueNotifier<int>(0);

  Timer? _verificationCooldownTimer;
  final ValueNotifier<int> verificationCooldownNotifier = ValueNotifier<int>(0);

  // Getters
  UserModel? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isEmailVerified => _currentUser?.isEmailVerified ?? false;
  bool get isLoading => _isLoading;
  bool get isCheckingSession => _isCheckingSession;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  bool get rememberMe => _rememberMe;
  String get rememberedEmail => _rememberedEmail;
  int get resetCooldown => resetCooldownNotifier.value;
  int get verificationCooldown => verificationCooldownNotifier.value;

  /// Initializes session and auto-login state
  Future<void> initialize() async {
    _isCheckingSession = true;
    notifyListeners();

    try {
      _rememberMe = _sessionService.getRememberMe();
      _rememberedEmail = _sessionService.getRememberedEmail() ?? '';

      if (_sessionService.hasActiveSession()) {
        _currentUser = await _authService.getCurrentUser();
        if (_currentUser != null) unawaited(_loadFullProfile());
      }

      // Do not auto-force user on boot so Login page opens first
    } catch (e) {
      _errorMessage = 'Failed to restore session. Please log in.';
    } finally {
      _isCheckingSession = false;
      notifyListeners();
    }
  }

  /// The sign-in reply carries only a name and email (and a class of "11th" for
  /// anyone who never gave one), so the real details are read separately.
  Future<void> _loadFullProfile() async {
    final id = _currentUser?.id;
    if (id == null || id.isEmpty) return;
    final user = await _authService.getStudentProfile(id);
    // The student may have signed out while this was loading.
    if (user == null || _currentUser?.id != id) return;
    _currentUser = user;
    notifyListeners();
  }

  // setAnyUser() used to live here. It built a logged-in, "verified" user
  // from any email with no credential check at all - a one-line auth bypass.

  void setRememberMe(bool value) {
    _rememberMe = value;
    notifyListeners();
  }

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  /// Sign In with real email and password
  Future<bool> login({required String email, required String password}) async {
    _setLoading(true);
    _errorMessage = null;
    _successMessage = null;

    try {
      final result = await _authService.login(
        email: email,
        password: password,
        rememberMe: _rememberMe,
      );

      if (result.isSuccess && result.user != null) {
        _currentUser = result.user;
        _successMessage = result.message;
        await _loadFullProfile();
        _setLoading(false);
        return true;
      } else {
        _errorMessage = result.message ?? 'Login failed. Please try again.';
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _errorMessage = 'A network or system error occurred. Please try again.';
      _setLoading(false);
      return false;
    }
  }

  /// Sign Up with student details matching backend API
  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
    String? phone,
    String? currentClass,
    String? interestedCourse,
    String? dateofBirth,
    String? gender,
    String? address,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    _successMessage = null;

    try {
      final result = await _authService.signUp(
        name: name,
        email: email,
        password: password,
        phone: phone,
        currentClass: currentClass,
        interestedCourse: interestedCourse,
        dateofBirth: dateofBirth,
        gender: gender,
        address: address,
      );

      if (result.isSuccess && result.user != null) {
        _currentUser = result.user;
        _successMessage = result.message;
        _setLoading(false);
        return true;
      } else {
        _errorMessage =
            result.message ?? 'Registration failed. Please try again.';
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _errorMessage = 'An error occurred during account creation. Please try again.';
      _setLoading(false);
      return false;
    }
  }

  /// Step 1: Send OTP to email for password reset
  Future<bool> sendOtp(String email) async {
    if (resetCooldown > 0) {
      _errorMessage =
          'Please wait $resetCooldown seconds before resending OTP.';
      notifyListeners();
      return false;
    }

    _setLoading(true);
    _errorMessage = null;
    _successMessage = null;

    try {
      final result = await _authService.sendOtp(email);
      if (result.isSuccess) {
        _successMessage = result.message;
        _startResetCooldown(60);
        _setLoading(false);
        return true;
      } else {
        _errorMessage = result.message ?? 'Failed to send OTP.';
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _errorMessage = 'Network error while requesting OTP. Please try again.';
      _setLoading(false);
      return false;
    }
  }

  /// Step 2: Verify OTP
  Future<bool> verifyOtp({required String email, required String otp}) async {
    _setLoading(true);
    _errorMessage = null;
    _successMessage = null;

    try {
      final result = await _authService.verifyOtp(email: email, otp: otp);
      if (result.isSuccess) {
        _successMessage = result.message;
        _setLoading(false);
        return true;
      } else {
        _errorMessage = result.message ?? 'OTP verification failed.';
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error verifying OTP. Please try again.';
      _setLoading(false);
      return false;
    }
  }

  /// Step 3: Reset Password
  Future<bool> resetPassword({
    required String email,
    required String newPassword,
    required String confirmPassword,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    _successMessage = null;

    try {
      final result = await _authService.resetPassword(
        email: email,
        newPassword: newPassword,
        confirmPassword: confirmPassword,
      );
      if (result.isSuccess) {
        _successMessage = result.message;
        _setLoading(false);
        return true;
      } else {
        _errorMessage = result.message ?? 'Password reset failed.';
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error resetting password. Please try again.';
      _setLoading(false);
      return false;
    }
  }

  /// Sends password reset link/email (delegates to sendOtp)
  Future<bool> sendPasswordReset(String email) async {
    return sendOtp(email);
  }

  /// Verifies current user's email with code or confirmation
  Future<bool> verifyEmail({required String code}) async {
    if (_currentUser == null) {
      _errorMessage = 'No authenticated user to verify.';
      notifyListeners();
      return false;
    }

    _setLoading(true);
    _errorMessage = null;
    _successMessage = null;

    try {
      final result = await _authService.verifyEmail(
        email: _currentUser!.email,
        code: code,
      );

      if (result.isSuccess && result.user != null) {
        _currentUser = result.user;
        _successMessage = result.message;
        _setLoading(false);
        return true;
      } else {
        _errorMessage = result.message ?? 'Verification failed.';
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _errorMessage = 'Verification failed. Please try again.';
      _setLoading(false);
      return false;
    }
  }

  /// Resends email verification code
  Future<bool> resendVerificationEmail() async {
    if (_currentUser == null) return false;
    if (verificationCooldown > 0) {
      _errorMessage =
          'Please wait $verificationCooldown seconds before resending.';
      notifyListeners();
      return false;
    }

    _setLoading(true);
    _errorMessage = null;
    _successMessage = null;

    try {
      final result = await _authService.resendVerificationEmail(
        _currentUser!.email,
      );
      if (result.isSuccess) {
        _successMessage = result.message;
        _startVerificationCooldown(60);
        _setLoading(false);
        return true;
      } else {
        _errorMessage = result.message;
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _errorMessage = 'Failed to resend verification. Please try again.';
      _setLoading(false);
      return false;
    }
  }

  /// Reloads / refreshes current user status (e.g. to check if verified)
  Future<void> refreshUserStatus() async {
    try {
      final user = await _authService.getCurrentUser();
      if (user != null) {
        _currentUser = user;
        notifyListeners();
      }
    } catch (_) {}
  }

  /// Signs out user and clears session
  Future<void> logout() async {
    _setLoading(true);
    try {
      await _authService.logout();
      _currentUser = null;
      _errorMessage = null;
      _successMessage = null;
    } finally {
      _setLoading(false);
    }
  }

  /// Permanently deletes the account. Returns null, or why it failed.
  Future<String?> deleteAccount() async {
    final result = await _authService.deleteAccount();
    if (!result.isSuccess) {
      return result.message ?? 'Could not delete your account. Please try again.';
    }
    _currentUser = null;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
    return null;
  }

  /// Change password
  Future<bool> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    _successMessage = null;

    try {
      final result = await _authService.changePassword(
        oldPassword: oldPassword,
        newPassword: newPassword,
      );
      if (result.isSuccess) {
        _successMessage = result.message;
        _setLoading(false);
        return true;
      } else {
        _errorMessage = result.message;
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _errorMessage = 'Failed to update password. Please try again.';
      _setLoading(false);
      return false;
    }
  }

  /// Update student profile details
  Future<bool> updateProfile({
    String? name,
    String? email,
    String? phone,
    String? currentClass,
    String? interestedCourse,
    String? gender,
    String? address,
    String? dateofBirth,
    String? avatarUrl,
  }) async {
    _setLoading(true);
    clearMessages();

    try {
      // Editing a profile while logged out used to invent a verified user and
      // then mint a session token for them. Now it simply refuses.
      if (_currentUser == null) {
        _errorMessage = 'Please log in again to update your profile.';
        _setLoading(false);
        return false;
      }
      final edited = _currentUser!.copyWith(
          name: (name != null && name.trim().isNotEmpty)
              ? name.trim()
              : _currentUser!.name,
          email: (email != null && email.trim().isNotEmpty)
              ? email.trim()
              : _currentUser!.email,
          phone: phone ?? _currentUser!.phone,
          currentClass: currentClass ?? _currentUser!.currentClass,
          interestedCourse: interestedCourse ?? _currentUser!.interestedCourse,
          gender: gender ?? _currentUser!.gender,
          address: address ?? _currentUser!.address,
          dateofBirth: dateofBirth ?? _currentUser!.dateofBirth,
          avatarUrl: avatarUrl ?? _currentUser!.avatarUrl,
        );

      // This used to be saved on the phone only and still said "updated".
      final result = await _authService.updateProfile(edited);
      if (!result.isSuccess) {
        _errorMessage = result.message;
        _setLoading(false);
        return false;
      }
      _currentUser = edited;
      // No session is created or refreshed here. Saving a profile is not a
      // login, and this used to invent a 'rc_token_...' bearer token.

      _successMessage = 'Profile details updated successfully!';
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = 'Failed to update profile. Please try again.';
      _setLoading(false);
      return false;
    }
  }

  void _setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }

  void _startResetCooldown(int seconds) {
    resetCooldownNotifier.value = seconds;
    _resetCooldownTimer?.cancel();
    _resetCooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (resetCooldownNotifier.value <= 1) {
        resetCooldownNotifier.value = 0;
        timer.cancel();
      } else {
        resetCooldownNotifier.value = resetCooldownNotifier.value - 1;
      }
      // No notifyListeners here, on purpose - see the notifier's doc comment.
    });
  }

  void _startVerificationCooldown(int seconds) {
    verificationCooldownNotifier.value = seconds;
    _verificationCooldownTimer?.cancel();
    _verificationCooldownTimer = Timer.periodic(const Duration(seconds: 1), (
      timer,
    ) {
      if (verificationCooldownNotifier.value <= 1) {
        verificationCooldownNotifier.value = 0;
        timer.cancel();
      } else {
        verificationCooldownNotifier.value =
            verificationCooldownNotifier.value - 1;
      }
    });
  }

  @override
  void dispose() {
    _resetCooldownTimer?.cancel();
    _verificationCooldownTimer?.cancel();
    resetCooldownNotifier.dispose();
    verificationCooldownNotifier.dispose();
    super.dispose();
  }
}

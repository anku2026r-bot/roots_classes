import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/network/api_client.dart';
import '../core/network/api_constants.dart';
import '../core/network/api_exceptions.dart';
import '../models/user_model.dart';
import 'session_service.dart';

/// Authentication response wrapper
class AuthResult {
  final bool isSuccess;
  final String? message;
  final UserModel? user;
  final String? sessionToken;
  final bool requiresEmailVerification;

  const AuthResult({
    required this.isSuccess,
    this.message,
    this.user,
    this.sessionToken,
    this.requiresEmailVerification = false,
  });

  factory AuthResult.success({
    required UserModel user,
    String? sessionToken,
    String? message,
    bool requiresEmailVerification = false,
  }) {
    return AuthResult(
      isSuccess: true,
      user: user,
      sessionToken: sessionToken,
      message: message,
      requiresEmailVerification: requiresEmailVerification,
    );
  }

  factory AuthResult.failure(String message) {
    return AuthResult(
      isSuccess: false,
      message: message,
    );
  }
}

/// Abstract AuthService defining contracts for Student API & Local fallback
abstract class AuthService {
  Future<AuthResult> signUp({
    required String name,
    required String email,
    required String password,
    String? phone,
    String? currentClass,
    String? interestedCourse,
    String? dateofBirth,
    String? gender,
    String? address,
  });

  Future<AuthResult> login({
    required String email,
    required String password,
    required bool rememberMe,
  });

  Future<AuthResult> sendOtp(String email);

  Future<AuthResult> verifyOtp({
    required String email,
    required String otp,
  });

  Future<AuthResult> resetPassword({
    required String email,
    required String newPassword,
    required String confirmPassword,
  });

  Future<AuthResult> sendPasswordResetEmail(String email);

  Future<AuthResult> verifyEmail({
    required String email,
    required String code,
  });

  Future<AuthResult> resendVerificationEmail(String email);

  Future<UserModel?> getCurrentUser();

  Future<void> saveUser(UserModel user);

  /// Saves the student's own details on the server.
  Future<AuthResult> updateProfile(UserModel user);

  Future<void> logout();

  /// Permanently deletes the signed-in student's account.
  Future<AuthResult> deleteAccount();

  Future<AuthResult> changePassword({
    required String oldPassword,
    required String newPassword,
  });

  Future<AuthResult> googleAuth({
    required String credential,
    required String email,
    required String fullName,
    String? googleId,
    String? profileImage,
  });

  Future<UserModel?> getStudentProfile(String studentId);
}

/// Sign-in and accounts, always through the server.
///
/// There is no offline copy any more. With no internet, sign-up used to create
/// an account that existed only on the phone and say "Account created
/// successfully", and "OTP sent" appeared although no email had gone out.
class ApiAuthService implements AuthService {
  static const String _keyStoredUser = 'rc_api_stored_user_json';
  final ApiClient _apiClient;
  final SharedPreferences _prefs;
  final SessionService _sessionService;

  ApiAuthService(
    this._apiClient,
    this._prefs,
    this._sessionService,
  );

  @override
  Future<AuthResult> signUp({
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
    // Only what the student entered. Missing details used to be filled with a
    // made-up date of birth, gender, address and phone number.
    final payload = {
      'fullName': name.trim(),
      'email': email.trim().toLowerCase(),
      'password': password,
      'phone': ?phone,
      'dateofBirth': ?dateofBirth,
      'gender': ?gender?.toLowerCase(),
      'currentClass': ?currentClass,
      'interestedCourse': ?interestedCourse,
      'address': ?address,
    };

    try {
      final response = await _apiClient.post(
        ApiConstants.studentRegister,
        body: payload,
      );

      if (response is Map<String, dynamic>) {
        if (response['success'] == false) {
          return AuthResult.failure(response['message'] ?? 'Registration failed.');
        }

        final token = response['token'] as String?;
        final userMap = response['user'] as Map<String, dynamic>?;

        if (userMap != null) {
          final user = UserModel.fromJson(userMap);
          await _saveStoredUser(user);

          if (token != null && token.isNotEmpty) {
            await _sessionService.saveSession(
              token: token,
              userId: user.id,
              rememberMe: true,
              email: user.email,
            );
          }

          return AuthResult.success(
            user: user,
            sessionToken: token,
            message: response['message'] ?? 'User registered successfully',
          );
        }
      }
      return AuthResult.failure('Unexpected server response during registration.');
    } on ApiException catch (e) {
      return AuthResult.failure(e.message);
    } catch (_) {
      return AuthResult.failure('Could not create your account right now. Please try again.');
    }
  }

  @override
  Future<AuthResult> login({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    final payload = {
      'email': email.trim().toLowerCase(),
      'password': password,
    };

    try {
      final response = await _apiClient.post(
        ApiConstants.studentLogin,
        body: payload,
      );

      if (response is Map<String, dynamic>) {
        if (response['success'] == false) {
          return AuthResult.failure(response['message'] ?? 'Invalid credentials.');
        }

        final token = (response['token'] ??
            response['accessToken'] ??
            response['jwt'] ??
            (response['data'] is Map ? response['data']['token'] : null)) as String?;

        final rawUser = response['user'] ??
            response['student'] ??
            response['data'] ??
            (response['_id'] != null || response['id'] != null ? response : null);

        final Map<String, dynamic>? userMap =
            rawUser is Map ? Map<String, dynamic>.from(rawUser) : null;

        if (userMap != null || token != null) {
          final user = userMap != null
              ? UserModel.fromJson(userMap)
              : UserModel(
                  id: 'user_${DateTime.now().millisecondsSinceEpoch}',
                  name: email.split('@').first,
                  email: email,
                  isEmailVerified: true,
                  createdAt: DateTime.now(),
                );
          await _saveStoredUser(user);

          if (token != null && token.isNotEmpty) {
            await _sessionService.saveSession(
              token: token,
              userId: user.id,
              rememberMe: rememberMe,
              email: user.email,
            );
          }

          return AuthResult.success(
            user: user,
            sessionToken: token,
            message: response['message']?.toString() ?? 'Login successful',
          );
        }
      }
      return AuthResult.failure('Invalid response received from server.');
    } on ApiException catch (e) {
      return AuthResult.failure(e.message);
    } catch (_) {
      return AuthResult.failure('Could not sign in right now. Please try again.');
    }
  }

  @override
  Future<AuthResult> sendOtp(String email) async {
    final payload = {
      'email': email.trim().toLowerCase(),
    };

    try {
      final response = await _apiClient.post(
        ApiConstants.studentSendOtp,
        body: payload,
      );

      if (response is Map<String, dynamic>) {
        if (response['success'] == false) {
          return AuthResult.failure(response['message'] ?? 'Failed to send OTP.');
        }
        return AuthResult(
          isSuccess: true,
          message: response['message'] ?? 'OTP sent successfully to your email',
        );
      }
      return AuthResult.failure('Unexpected response from server.');
    } on ApiException catch (e) {
      return AuthResult.failure(e.message);
    } catch (_) {
      return AuthResult.failure('Could not send the OTP right now. Please try again.');
    }
  }

  @override
  Future<AuthResult> verifyOtp({
    required String email,
    required String otp,
  }) async {
    final payload = {
      'email': email.trim().toLowerCase(),
      'otp': otp.trim(),
    };

    try {
      final response = await _apiClient.post(
        ApiConstants.studentVerifyOtp,
        body: payload,
      );

      if (response is Map<String, dynamic>) {
        if (response['success'] == false) {
          return AuthResult.failure(response['message'] ?? 'Invalid OTP.');
        }
        return AuthResult(
          isSuccess: true,
          message: response['message'] ?? 'OTP verified successfully',
        );
      }
      return AuthResult.failure('Unexpected response from server.');
    } on ApiException catch (e) {
      return AuthResult.failure(e.message);
    } catch (_) {
      return AuthResult.failure('Could not check the OTP right now. Please try again.');
    }
  }

  @override
  Future<AuthResult> resetPassword({
    required String email,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final payload = {
      'email': email.trim().toLowerCase(),
      'newPassword': newPassword,
      'confirmPassword': confirmPassword,
    };

    try {
      final response = await _apiClient.post(
        ApiConstants.studentResetPassword,
        body: payload,
      );

      if (response is Map<String, dynamic>) {
        if (response['success'] == false) {
          return AuthResult.failure(response['message'] ?? 'Password reset failed.');
        }
        return AuthResult(
          isSuccess: true,
          message: response['message'] ?? 'Password reset successful',
        );
      }
      return AuthResult.failure('Unexpected response from server.');
    } on ApiException catch (e) {
      return AuthResult.failure(e.message);
    } catch (_) {
      return AuthResult.failure('Could not reset your password right now. Please try again.');
    }
  }

  @override
  Future<AuthResult> sendPasswordResetEmail(String email) async {
    return sendOtp(email);
  }

  @override
  Future<AuthResult> verifyEmail({required String email, required String code}) async {
    return verifyOtp(email: email, otp: code);
  }

  @override
  Future<AuthResult> resendVerificationEmail(String email) async {
    return sendOtp(email);
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    final raw = _prefs.getString(_keyStoredUser);
    if (raw != null && raw.isNotEmpty) {
      try {
        return UserModel.fromJson(jsonDecode(raw));
      } catch (_) {}
    }
    return null;
  }

  Future<void> _saveStoredUser(UserModel user) async {
    await _prefs.setString(_keyStoredUser, jsonEncode(user.toJson()));
  }

  @override
  Future<void> saveUser(UserModel user) async {
    await _saveStoredUser(user);
  }

  @override
  Future<AuthResult> updateProfile(UserModel user) async {
    try {
      final response = await _apiClient.post(
        ApiConstants.studentEditProfile,
        body: {
          'studentId': user.id,
          'fullName': user.name,
          'phone': ?user.phone,
          'currentClass': ?user.currentClass,
          'interestedCourse': ?user.interestedCourse,
          'gender': ?user.gender?.toLowerCase(),
          'address': ?user.address,
          'dateofBirth': ?user.dateofBirth,
        },
      );
      if (response is Map && response['success'] == true) {
        await _saveStoredUser(user);
        return AuthResult.success(user: user);
      }
      return AuthResult.failure('Could not save your profile. Please try again.');
    } on UnauthorizedException {
      return AuthResult.failure('Your sign-in has expired. Please sign in again.');
    } on ApiException catch (e) {
      return AuthResult.failure(e.message);
    } catch (_) {
      return AuthResult.failure('Could not save your profile. Please try again.');
    }
  }

  @override
  Future<void> logout() async {
    await _sessionService.clearSession();
    await _prefs.remove(_keyStoredUser);
    // Left behind by older versions, which kept password hashes on the phone.
    await _prefs.remove('rc_registered_users_db');
  }

  @override
  Future<AuthResult> deleteAccount() async {
    try {
      final response = await _apiClient.delete(ApiConstants.studentDeleteAccount);
      if (response is! Map<String, dynamic> || response['success'] != true) {
        return AuthResult.failure('Could not delete your account. Please try again.');
      }
    } on UnauthorizedException {
      return AuthResult.failure(
        'Your sign-in has expired. Sign out, sign in again, then delete your account.',
      );
    } on ApiException catch (e) {
      return AuthResult.failure(
        e.statusCode == 403
            ? e.message
            : 'Could not delete your account. Check your internet and try again.',
      );
    } catch (_) {
      return AuthResult.failure(
        'Could not delete your account. Check your internet and try again.',
      );
    }

    // The account is gone, so nothing of it may stay on the phone either: this
    // also drops saved results, enrolments and the remembered email.
    await _prefs.clear();
    return const AuthResult(isSuccess: true);
  }

  @override
  Future<AuthResult> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    // This used to write a new hash into on-device storage and tell the
    // student their password had changed, while the real account was
    // untouched. Now it goes to the server, or it fails honestly.
    final user = await getCurrentUser();
    if (user == null) {
      return AuthResult.failure('Please log in again to change your password.');
    }

    try {
      final response = await _apiClient.post(
        ApiConstants.studentChangePassword,
        body: {
          'email': user.email,
          'oldPassword': oldPassword,
          'newPassword': newPassword,
        },
      );

      if (response is Map<String, dynamic> && response['success'] == true) {
        return AuthResult.success(
          user: user,
          message: (response['message'] ?? 'Password changed successfully.') as String,
        );
      }

      return AuthResult.failure(
        (response is Map<String, dynamic> && response['message'] is String)
            ? response['message'] as String
            : 'Could not change your password. Please try again.',
      );
    } catch (e) {
      return AuthResult.failure(
        'Could not change your password right now. Please try again when you '
        'are online.',
      );
    }
  }

  @override
  Future<AuthResult> googleAuth({
    required String credential,
    required String email,
    required String fullName,
    String? googleId,
    String? profileImage,
  }) async {
    final payload = {
      'credential': credential,
      'email': email.trim().toLowerCase(),
      'fullName': fullName,
      'googleId': googleId ?? '',
      'profileImage': profileImage ?? '',
    };

    try {
      final response = await _apiClient.post(
        ApiConstants.studentGoogleAuth,
        body: payload,
      );

      if (response is Map<String, dynamic>) {
        if (response['success'] == false) {
          return AuthResult.failure(response['message'] ?? 'Google auth failed.');
        }

        final token = response['token'] as String?;
        final userMap = response['user'] as Map<String, dynamic>?;

        if (userMap != null) {
          final user = UserModel.fromJson(userMap);
          await _saveStoredUser(user);

          if (token != null && token.isNotEmpty) {
            await _sessionService.saveSession(
              token: token,
              userId: user.id,
              rememberMe: true,
              email: user.email,
            );
          }

          return AuthResult.success(
            user: user,
            sessionToken: token,
            message: response['message'] ?? 'Google Login successful',
          );
        }
      }
      return AuthResult.failure('Unexpected server response during Google auth.');
    } catch (e) {
      return AuthResult.failure('Google sign-in failed. Please try again.');
    }
  }

  @override
  Future<UserModel?> getStudentProfile(String studentId) async {
    try {
      final response = await _apiClient.post(
        ApiConstants.studentGetProfile,
        body: {'studentId': studentId},
      );

      if (response is Map<String, dynamic> && response['user'] != null) {
        final user = UserModel.fromJson(Map<String, dynamic>.from(response['user']));
        await _saveStoredUser(user);
        return user;
      }
    } catch (_) {}

    return await getCurrentUser();
  }
}

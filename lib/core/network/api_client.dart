import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../services/session_service.dart';
import '../utils/app_logger.dart';
import 'api_constants.dart';
import 'api_exceptions.dart';

class ApiClient {
  final http.Client _client;
  final SessionService _sessionService;

  ApiClient({
    http.Client? client,
    required SessionService sessionService,
  })  : _client = client ?? http.Client(),
        _sessionService = sessionService;

  Map<String, String> _buildHeaders({Map<String, String>? extraHeaders}) {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    final token = _sessionService.getSessionToken();
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }

    if (extraHeaders != null) {
      headers.addAll(extraHeaders);
    }
    return headers;
  }

  static String? _verifiedBaseUrl;
  static DateTime? _lastUnreachableTimestamp;
  static const Duration _offlineCooldown = Duration(seconds: 15);

  /// The one and only host we talk to.
  ///
  /// This used to also try a hardcoded home machine (192.168.1.26) and an
  /// emulator loopback whenever the base URL said localhost, and then latch
  /// the app onto whichever host answered first. On a shared network that
  /// meant a stranger's device could receive the student's login over plain
  /// HTTP. Now there is exactly one candidate: the configured base URL.
  List<String> get _candidateBaseUrls => [ApiConstants.baseUrl];

  /// Sends a GET request
  Future<dynamic> get(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) async {
    final now = DateTime.now();
    if (_lastUnreachableTimestamp != null &&
        now.difference(_lastUnreachableTimestamp!) < _offlineCooldown &&
        _verifiedBaseUrl == null) {
      // Backend was unreachable a moment ago; fast fail immediately so offline/cached data loads in 0ms
      throw NetworkException('Backend currently unreachable (fast-fail mode)');
    }

    final requestHeaders = _buildHeaders(extraHeaders: headers);
    final stopwatch = Stopwatch()..start();
    final candidateBases = _candidateBaseUrls;

    Object? lastError;
    for (int i = 0; i < candidateBases.length; i++) {
      final base = candidateBases[i];
      final fullUrl = endpoint.startsWith('http') ? endpoint : '$base$endpoint';
      Uri uri = Uri.parse(fullUrl);
      if (queryParameters != null && queryParameters.isNotEmpty) {
        final stringParams = queryParameters.map((k, v) => MapEntry(k, v.toString()));
        uri = uri.replace(queryParameters: stringParams);
      }

      AppLogger.logRequest(
        method: 'GET',
        uri: uri,
        headers: requestHeaders,
      );

      try {
        var response = await _client
            .get(uri, headers: requestHeaders)
            .timeout(ApiConstants.receiveTimeout);

        // Follow redirect if 301, 302, 303, 307, 308
        if ((response.statusCode >= 301 && response.statusCode <= 308) &&
            response.headers['location'] != null) {
          final loc = response.headers['location']!;
          final redirectUri = Uri.parse(loc.startsWith('http') ? loc : '$base$loc');
          response = await _client
              .get(redirectUri, headers: requestHeaders)
              .timeout(ApiConstants.receiveTimeout);
        }

        AppLogger.logResponse(
          method: 'GET',
          uri: uri,
          statusCode: response.statusCode,
          duration: stopwatch.elapsed,
          body: response.body,
        );

        _verifiedBaseUrl = base;
        _lastUnreachableTimestamp = null;

        return _handleResponse(response);
      } on SocketException catch (e) {
        lastError = e;
        AppLogger.logHttpError(method: 'GET', uri: uri, error: e);
      } on TimeoutException catch (e) {
        lastError = e;
        AppLogger.logHttpError(method: 'GET', uri: uri, error: e);
      } on http.ClientException catch (e) {
        lastError = e;
        AppLogger.logHttpError(method: 'GET', uri: uri, error: e);
      } catch (e) {
        AppLogger.logHttpError(method: 'GET', uri: uri, error: e);
        rethrow;
      }
    }

    _lastUnreachableTimestamp = DateTime.now();
    _verifiedBaseUrl = null;

    if (lastError is TimeoutException) {
      throw TimeoutException();
    }
    throw NetworkException('Unable to reach backend server at ${ApiConstants.baseUrl}.');
  }

  /// Sends a POST request
  Future<dynamic> post(
    String endpoint, {
    dynamic body,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) async {
    final now = DateTime.now();
    if (_lastUnreachableTimestamp != null &&
        now.difference(_lastUnreachableTimestamp!) < _offlineCooldown &&
        _verifiedBaseUrl == null) {
      // Backend was unreachable a moment ago; fast fail immediately so offline/cached data loads in 0ms
      throw NetworkException('Backend currently unreachable (fast-fail mode)');
    }

    final requestHeaders = _buildHeaders(extraHeaders: headers);
    final stopwatch = Stopwatch()..start();
    final candidateBases = _candidateBaseUrls;

    Object? lastError;
    for (int i = 0; i < candidateBases.length; i++) {
      final base = candidateBases[i];
      final fullUrl = endpoint.startsWith('http') ? endpoint : '$base$endpoint';
      Uri uri = Uri.parse(fullUrl);
      if (queryParameters != null && queryParameters.isNotEmpty) {
        final stringParams = queryParameters.map((k, v) => MapEntry(k, v.toString()));
        uri = uri.replace(queryParameters: stringParams);
      }

      AppLogger.logRequest(
        method: 'POST',
        uri: uri,
        headers: requestHeaders,
        body: body,
      );

      try {
        var response = await _client
            .post(
              uri,
              headers: requestHeaders,
              body: body != null ? jsonEncode(body) : null,
            )
            .timeout(ApiConstants.receiveTimeout);

        // Follow redirect if 301, 302, 307, 308
        if ((response.statusCode >= 301 && response.statusCode <= 308) &&
            response.headers['location'] != null) {
          final loc = response.headers['location']!;
          final redirectUri = Uri.parse(loc.startsWith('http') ? loc : '$base$loc');
          response = await _client
              .post(
                redirectUri,
                headers: requestHeaders,
                body: body != null ? jsonEncode(body) : null,
              )
              .timeout(ApiConstants.receiveTimeout);
        }

        AppLogger.logResponse(
          method: 'POST',
          uri: uri,
          statusCode: response.statusCode,
          duration: stopwatch.elapsed,
          body: response.body,
        );

        _verifiedBaseUrl = base;
        _lastUnreachableTimestamp = null;

        return _handleResponse(response);
      } on SocketException catch (e) {
        lastError = e;
        AppLogger.logHttpError(method: 'POST', uri: uri, error: e);
      } on TimeoutException catch (e) {
        lastError = e;
        AppLogger.logHttpError(method: 'POST', uri: uri, error: e);
      } on http.ClientException catch (e) {
        lastError = e;
        AppLogger.logHttpError(method: 'POST', uri: uri, error: e);
      } catch (e) {
        AppLogger.logHttpError(method: 'POST', uri: uri, error: e);
        rethrow;
      }
    }

    _lastUnreachableTimestamp = DateTime.now();
    _verifiedBaseUrl = null;

    if (lastError is TimeoutException) {
      throw TimeoutException();
    }
    throw NetworkException('Unable to reach backend server at ${ApiConstants.baseUrl}.');
  }

  dynamic _handleResponse(http.Response response) {
    final int code = response.statusCode;
    dynamic body;

    try {
      if (response.body.isNotEmpty) {
        body = jsonDecode(response.body);
      }
    } catch (_) {
      body = response.body;
    }

    if (code >= 200 && code < 300) {
      if (body is String &&
          (body.trim().toLowerCase().startsWith('<!doctype html') ||
              body.trim().toLowerCase().startsWith('<html'))) {
        throw NotFoundException('API endpoint not found (HTML page returned).');
      }
      return body;
    }

    final message = _extractErrorMessage(body, code);

    switch (code) {
      case 400:
        throw ApiException(message, statusCode: 400, details: body);
      case 401:
        throw UnauthorizedException(message);
      case 403:
        throw ApiException(message, statusCode: 403, details: body);
      case 404:
        throw NotFoundException(message);
      case 409:
        throw ApiException(message, statusCode: 409, details: body);
      case 422:
        throw ApiException(message, statusCode: 422, details: body);
      case 429:
        throw ApiException(message, statusCode: 429, details: body);
      case 500:
      case 502:
      case 503:
      case 504:
        throw ServerException(message);
      default:
        throw ApiException(message, statusCode: code, details: body);
    }
  }

  String _extractErrorMessage(dynamic body, int statusCode) {
    if (body is Map) {
      if (body['message'] is String && (body['message'] as String).trim().isNotEmpty) {
        return (body['message'] as String).trim();
      }
      if (body['error'] is String && (body['error'] as String).trim().isNotEmpty) {
        return (body['error'] as String).trim();
      }
      if (body['msg'] is String && (body['msg'] as String).trim().isNotEmpty) {
        return (body['msg'] as String).trim();
      }
    }
    switch (statusCode) {
      case 400:
        return 'Invalid request details. Please check your inputs.';
      case 401:
        return 'Incorrect email or password. Please try again.';
      case 403:
        return 'Access denied. You do not have permission for this action.';
      case 404:
        return 'Requested service or resource not found.';
      case 409:
        return 'An account with this email address already exists. Please sign in instead.';
      case 422:
        return 'Validation failed. Please verify your submitted information.';
      case 429:
        return 'Too many attempts. Please try again in a few moments.';
      case 500:
      case 502:
      case 503:
      case 504:
        return 'Server is temporarily busy or updating. Please try again shortly.';
      default:
        if (statusCode >= 300 && statusCode < 400) {
          return 'Request was redirected. Please try again.';
        }
        return 'Unable to complete request. Please try again.';
    }
  }
}

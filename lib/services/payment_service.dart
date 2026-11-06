import '../core/network/api_client.dart';
import '../core/network/api_constants.dart';
import '../core/utils/app_logger.dart';
import '../models/payment_order_model.dart';

/// Result of asking the server to check a coupon code.
typedef CouponCheck = ({bool valid, double discountInRupees, String message});

/// Everything to do with money goes through OUR backend.
///
/// Deliberate rules in this file - please keep them:
///  * No Razorpay key secret in the app. The secret is the password to the
///    Razorpay account. It must only ever exist on the server.
///  * The app never calls Razorpay's Orders API directly.
///  * The order id, the publishable key id and the amount all come back from
///    our server. The phone never decides what a course costs.
///  * Nothing here invents a success. If the server cannot be reached the
///    caller gets null, or success == false, and must show a real error.
class PaymentService {
  final ApiClient _apiClient;

  PaymentService(this._apiClient);

  /// Asks our backend to create a Razorpay order.
  ///
  /// Returns null if the order could not be created - never a made-up order.
  ///
  /// [expectedAmountInPaise] is what the student was just shown on screen. If
  /// the server prices the item differently we refuse the order rather than
  /// charging a different amount than the one displayed.
  ///
  /// BACKEND REQUIREMENT: /payment/create-payment must work out the price from
  /// courseId / testId and the coupon on the server, and must ignore any amount
  /// sent by the app. The `amount` below is sent only for backwards
  /// compatibility with the current endpoint.
  Future<PaymentOrderModel?> createPaymentOrder({
    String? courseId,
    String? testId,
    required String studentId,
    required int expectedAmountInPaise,
    String? couponCode,
  }) async {
    final payload = <String, dynamic>{
      'studentId': studentId,
      'amount': expectedAmountInPaise,
    };
    if (courseId != null) payload['courseId'] = courseId;
    if (testId != null) payload['testId'] = testId;
    if (couponCode != null && couponCode.isNotEmpty) {
      payload['couponCode'] = couponCode;
    }

    try {
      final response = await _apiClient.post(
        ApiConstants.paymentCreateOrder,
        body: payload,
      );

      if (response is! Map<String, dynamic> || response['success'] != true) {
        AppLogger.e(
          'Server refused to create the order: $response',
          tag: 'PAYMENT',
        );
        return null;
      }

      final order = PaymentOrderModel.fromJson(response);

      // A usable order needs all three of these. Without them the payment
      // cannot be tied to a server-side order and so cannot be verified.
      if (order.orderId.isEmpty || order.keyId.isEmpty || order.amount <= 0) {
        AppLogger.e(
          'Order response is incomplete (orderId/keyId/amount missing).',
          tag: 'PAYMENT',
        );
        return null;
      }

      if (order.amount != expectedAmountInPaise) {
        AppLogger.e(
          'Server price (${order.amount}p) differs from the price shown '
          '($expectedAmountInPaise p). Refusing to charge.',
          tag: 'PAYMENT',
        );
        return null;
      }

      return order;
    } catch (e) {
      AppLogger.e('Could not create the payment order: $e', tag: 'PAYMENT');
      return null;
    }
  }

  /// Asks the server whether a coupon code is real and what it is worth.
  ///
  /// Coupons are never decided on the phone. A code that cannot be checked
  /// gives no discount.
  ///
  /// BACKEND REQUIREMENT: /payment/validate-coupon does not exist yet. Until it
  /// does, every coupon is correctly refused.
  Future<CouponCheck> validateCoupon({
    required String code,
    String? courseId,
    String? testId,
  }) async {
    final payload = <String, dynamic>{'couponCode': code};
    if (courseId != null) payload['courseId'] = courseId;
    if (testId != null) payload['testId'] = testId;

    try {
      final response = await _apiClient.post(
        ApiConstants.paymentValidateCoupon,
        body: payload,
      );

      if (response is Map<String, dynamic> && response['valid'] == true) {
        final discount = response['discountInRupees'] ?? response['discount'];
        return (
          valid: true,
          discountInRupees: discount is num ? discount.toDouble() : 0.0,
          message: (response['message'] ?? 'Coupon applied.') as String,
        );
      }

      return (
        valid: false,
        discountInRupees: 0.0,
        message: (response is Map<String, dynamic> && response['message'] is String)
            ? response['message'] as String
            : 'This coupon is not valid.',
      );
    } catch (e) {
      AppLogger.w('Coupon check failed: $e', tag: 'PAYMENT');
      return (
        valid: false,
        discountInRupees: 0.0,
        message: 'We could not check this coupon right now. Please try again.',
      );
    }
  }

  /// Asks the server to verify the Razorpay signature and complete enrolment.
  ///
  /// Returns success == false when we could not confirm it. The caller must NOT
  /// unlock anything unless success == true.
  Future<PaymentVerificationResult> verifyPayment({
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
    required String enrollmentId,
    bool isTest = false,
  }) async {
    final payload = {
      'razorpay_order_id': razorpayOrderId,
      'razorpay_payment_id': razorpayPaymentId,
      'razorpay_signature': razorpaySignature,
      'enrollmentId': enrollmentId,
      'isTest': isTest,
    };

    try {
      final response = await _apiClient.post(
        ApiConstants.paymentVerify,
        body: payload,
      );

      if (response is Map<String, dynamic>) {
        return PaymentVerificationResult.fromJson(response);
      }

      AppLogger.e(
        'Unexpected verification response: $response',
        tag: 'PAYMENT',
      );
      return const PaymentVerificationResult(
        success: false,
        message: 'The server gave an unexpected answer while confirming your payment.',
      );
    } catch (e) {
      AppLogger.e('Payment verification failed: $e', tag: 'PAYMENT');
      return const PaymentVerificationResult(
        success: false,
        message: 'We could not confirm your payment with our server. '
            'Please keep your transaction ID and contact the centre - '
            'do not pay again.',
      );
    }
  }

  /// Fetches purchased courses for a student (POST /payment/get-my-course)
  Future<List<PurchasedItemModel>> getMyPurchasedCourses(String studentId) async {
    try {
      final response = await _apiClient.post(
        ApiConstants.paymentMyCourses,
        body: {'studentId': studentId},
      );

      if (response is Map<String, dynamic> && response['courses'] != null) {
        final List<dynamic> list = response['courses'];
        return list
            .map((e) => PurchasedItemModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
    } catch (e) {
      AppLogger.w('Could not load purchased courses: $e', tag: 'PAYMENT');
    }

    return [];
  }

  /// Fetches purchased tests for a student (POST /payment/get-purchased-tests)
  Future<List<PurchasedItemModel>> getPurchasedTests(String studentId) async {
    try {
      final response = await _apiClient.post(
        ApiConstants.paymentPurchasedTests,
        body: {'studentId': studentId},
      );

      if (response is Map<String, dynamic> && response['tests'] != null) {
        final List<dynamic> list = response['tests'];
        return list
            .map((e) => PurchasedItemModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
    } catch (e) {
      AppLogger.w('Could not load purchased tests: $e', tag: 'PAYMENT');
    }

    return [];
  }
}

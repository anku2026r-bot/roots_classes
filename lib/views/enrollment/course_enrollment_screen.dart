import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/app_navigator.dart';
import '../widgets/app_card.dart';
import '../../models/class_model.dart';
import '../../models/test_series_model.dart';
import '../../controllers/classes_controller.dart';
import '../../controllers/test_series_controller.dart';
import '../../controllers/home_controller.dart';
import '../../controllers/auth_controller.dart';
import '../../models/payment_order_model.dart';
import '../../services/payment_service.dart';
import '../../services/session_service.dart';

class CourseEnrollmentScreen extends StatefulWidget {
  final ClassModel? classItem;
  final TestSeriesModel? testSeriesItem;

  const CourseEnrollmentScreen({
    super.key,
    this.classItem,
    this.testSeriesItem,
  }) : assert(classItem != null || testSeriesItem != null);

  @override
  State<CourseEnrollmentScreen> createState() => _CourseEnrollmentScreenState();
}

class _CourseEnrollmentScreenState extends State<CourseEnrollmentScreen> {
  final _couponController = TextEditingController();
  late Razorpay _razorpay;
  /// A stable id, not a label. This used to hold `title.split(' ')[0]`, so
  /// picking "Pay at Offline Center (Ludhiana)" stored 'Pay' while
  /// _handlePayment compared against the full sentence - meaning the offline
  /// branch could never fire and an offline pick silently opened Razorpay.
  String _selectedPaymentMethod = 'upi';

  static const Map<String, String> _paymentMethodLabels = {
    'upi': 'UPI (Google Pay, PhonePe, Paytm)',
    'card': 'Credit / Debit Card',
    'netbanking': 'Net Banking',
    'offline': 'Pay at Offline Center (Ludhiana)',
  };

  String get _paymentMethodLabel =>
      _paymentMethodLabels[_selectedPaymentMethod] ?? _selectedPaymentMethod;
  bool _isProcessing = false;
  bool _isSuccess = false;
  String? _appliedCoupon;
  bool _isCheckingCoupon = false;
  double _discountAmount = 0.0;
  String? _transactionId;
  String? _currentOrderId;
  String? _currentEnrollmentId;

  String get _title => widget.classItem?.title ?? widget.testSeriesItem?.title ?? 'Program';
  double get _rawPrice => widget.classItem?.price ?? widget.testSeriesItem?.price ?? 0.0;
  double get _finalPrice => (_rawPrice - _discountAmount).clamp(0.0, double.infinity);
  String get _category => widget.classItem?.category ?? widget.testSeriesItem?.category ?? 'General';
  String get _validity => widget.classItem?.validity ?? '1 Year Full Access';

  @override
  void initState() {
    super.initState();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  @override
  void dispose() {
    _razorpay.clear();
    _couponController.dispose();
    super.dispose();
  }

  /// Coupons are checked by the server, never by the app. A code the server
  /// cannot confirm gives no discount.
  Future<void> _applyCoupon() async {
    final code = _couponController.text.trim().toUpperCase();
    if (code.isEmpty) return;

    PaymentService? paymentService;
    try {
      paymentService = context.read<PaymentService>();
    } catch (_) {}

    if (paymentService == null) {
      _showCouponMessage('Coupons cannot be checked right now.', isError: true);
      return;
    }

    setState(() => _isCheckingCoupon = true);

    final result = await paymentService.validateCoupon(
      code: code,
      courseId: widget.classItem?.id,
      testId: widget.testSeriesItem?.id,
    );

    if (!mounted) return;

    setState(() {
      _isCheckingCoupon = false;
      if (result.valid) {
        _appliedCoupon = code;
        _discountAmount = result.discountInRupees.clamp(0.0, _rawPrice);
      } else {
        _appliedCoupon = null;
        _discountAmount = 0.0;
      }
    });

    _showCouponMessage(result.message, isError: !result.valid);
  }

  void _showCouponMessage(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.error : AppColors.success,
      ),
    );
  }

  /// Stops a checkout and tells the student why, without unlocking anything.
  void _failCheckout(String message) {
    if (!mounted) return;
    setState(() {
      _isProcessing = false;
      _isSuccess = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
        duration: const Duration(seconds: 8),
      ),
    );
  }

  Future<void> _handlePayment() async {
    // 1. Genuinely free item (the course itself costs nothing).
    // A discount can no longer open this path - a 100% coupon still has to be
    // confirmed by the server through the normal order flow.
    if (_rawPrice == 0 && _discountAmount == 0) {
      setState(() => _isProcessing = true);
      try {
        final classesController = context.read<ClassesController>();
        final testSeriesController = context.read<TestSeriesController>();
        final homeController = context.read<HomeController>();

        if (widget.classItem != null) {
          await classesController.enrollClass(widget.classItem!.id);
        } else if (widget.testSeriesItem != null) {
          await testSeriesController.unlockTestSeries(widget.testSeriesItem!.id);
        }
        homeController.fetchHomeData();

        if (mounted) {
          setState(() {
            _isProcessing = false;
            _isSuccess = true;
            _transactionId = 'FREE_SCHOLARSHIP_${DateTime.now().millisecondsSinceEpoch}';
          });
        }
      } catch (e) {
        if (mounted) {
          setState(() => _isProcessing = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Enrollment failed: $e'), backgroundColor: AppColors.error),
          );
        }
      }
      return;
    }

    // 2. Offline centre payment. No money has been received yet, so we must
    // not show a paid-and-done screen or unlock anything.
    if (_selectedPaymentMethod == 'offline') {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please pay ₹${_finalPrice.toInt()} at the Ludhiana centre. '
            'Your access opens once the centre records the payment.',
          ),
          backgroundColor: AppColors.primary,
          duration: const Duration(seconds: 6),
        ),
      );
      return;
    }

    // 3. Online Razorpay Checkout (UPI: PhonePe, GPay, Paytm, Cards, Net Banking)
    setState(() => _isProcessing = true);

    try {
      PaymentService? paymentService;
      try {
        paymentService = context.read<PaymentService>();
      } catch (_) {}

      SessionService? sessionService;
      try {
        sessionService = context.read<SessionService>();
      } catch (_) {}

      AuthController? authController;
      try {
        authController = context.read<AuthController>();
      } catch (_) {}

      // A payment the server cannot attribute to a real student is useless.
      final studentId = sessionService?.getActiveUserId() ?? authController?.currentUser?.id;
      if (studentId == null || studentId.isEmpty) {
        _failCheckout('Please log in again before paying.');
        return;
      }

      final user = authController?.currentUser;
      final userName = user?.name ?? '';
      final userEmail = user?.email ?? '';
      final userPhone = user?.phone ?? '';

      if (paymentService == null) {
        _failCheckout('Payments are unavailable right now. Please try again.');
        return;
      }

      // Ask our server to create the order. It decides the real price.
      final PaymentOrderModel? order = await paymentService.createPaymentOrder(
        courseId: widget.classItem?.id,
        testId: widget.testSeriesItem?.id,
        studentId: studentId,
        expectedAmountInPaise: (_finalPrice * 100).round(),
        couponCode: _appliedCoupon,
      );

      if (!mounted) return;

      // Without a server order this payment could never be tied to anything,
      // and so could never be verified. Refuse rather than take money blindly.
      if (order == null) {
        _failCheckout(
          'We could not start this payment. Please check your connection and '
          'try again, or pay at the centre.',
        );
        return;
      }

      _currentOrderId = order.orderId;
      _currentEnrollmentId = order.enrollmentId;

      final prefill = <String, dynamic>{};
      if (userPhone.isNotEmpty) prefill['contact'] = userPhone;
      if (userEmail.isNotEmpty) prefill['email'] = userEmail;
      if (userName.isNotEmpty) prefill['name'] = userName;

      final options = <String, dynamic>{
        // All three come from our server, never from this screen.
        'key': order.keyId,
        'order_id': order.orderId,
        'amount': order.amount,
        'currency': order.currency,
        'name': 'Roots Classes Ludhiana',
        'description': _title,
        'timeout': 300,
        if (prefill.isNotEmpty) 'prefill': prefill,
        'retry': {'enabled': true, 'max_count': 1},
        'send_sms_hash': true,
        'external': {
          'wallets': ['paytm']
        }
      };

      // Nothing is marked successful here. Only a server-verified payment in
      // _handlePaymentSuccess may unlock anything.
      _razorpay.open(options);
    } catch (e) {
      if (mounted) {
        setState(() => _isProcessing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not launch payment gateway: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    if (!mounted) return;

    try {
      PaymentService? paymentService;
      try {
        paymentService = context.read<PaymentService>();
      } catch (_) {}

      ClassesController? classesController;
      try {
        classesController = context.read<ClassesController>();
      } catch (_) {}

      TestSeriesController? testSeriesController;
      try {
        testSeriesController = context.read<TestSeriesController>();
      } catch (_) {}

      HomeController? homeController;
      try {
        homeController = context.read<HomeController>();
      } catch (_) {}

      final paymentId = response.paymentId ?? '';
      final orderId = response.orderId ?? _currentOrderId ?? '';
      final signature = response.signature ?? '';

      // 1. The server must confirm the payment before anything opens up.
      if (paymentService == null) {
        _failCheckout(
          'Your payment went through but we could not confirm it. Please keep '
          'transaction ID $paymentId and contact the centre - do not pay again.',
        );
        return;
      }

      final verification = await paymentService.verifyPayment(
        razorpayOrderId: orderId,
        razorpayPaymentId: paymentId,
        razorpaySignature: signature,
        enrollmentId: _currentEnrollmentId ?? '',
        isTest: false,
      );

      if (!mounted) return;

      if (!verification.success) {
        _failCheckout('${verification.message} Transaction ID: $paymentId');
        return;
      }

      // 2. Unlock batch or test series
      if (widget.classItem != null && classesController != null) {
        await classesController.enrollClass(widget.classItem!.id);
      } else if (widget.testSeriesItem != null && testSeriesController != null) {
        await testSeriesController.unlockTestSeries(widget.testSeriesItem!.id);
      }

      // 3. Refresh home data
      homeController?.fetchHomeData();

      if (mounted) {
        setState(() {
          _isProcessing = false;
          _isSuccess = true; // ONLY ON REAL VERIFIED SUCCESS UNLOAD/CONFIRM
          _transactionId = paymentId;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isProcessing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Payment verification issue: $e. Transaction ID: ${response.paymentId}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    if (!mounted) return;
    setState(() {
      _isProcessing = false;
      _isSuccess = false; // BINA PAYMENT HUYE UNLOAD NAHI HOGA
    });
    final errorMsg = response.message != null && response.message!.isNotEmpty
        ? response.message!
        : 'Payment cancelled or declined by user';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Payment incomplete: $errorMsg. Please retry.'),
        backgroundColor: AppColors.error,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('External wallet chosen: ${response.walletName ?? "Wallet"}. Please complete payment.'),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isSuccess ? 'Enrollment Confirmed' : 'Checkout & Enrollment',
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => AppNavigator.pop(context),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh Order Summary',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () async {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Refreshing order summary...'), duration: Duration(milliseconds: 600)),
              );
              await Future.delayed(const Duration(milliseconds: 350));
              if (mounted) setState(() {});
            },
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await Future.delayed(const Duration(milliseconds: 350));
            if (mounted) setState(() {});
          },
          child: _isSuccess ? _buildSuccessView() : _buildCheckoutView(),
        ),
      ),
    );
  }

  Widget _buildCheckoutView() {
    final palette = context.palette;
    final accent = context.colors.primary;

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpace.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Order Summary Card
          Container(
            padding: const EdgeInsets.all(AppSpace.xl),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: context.isDark
                    ? [palette.card, palette.background]
                    : const [AppColors.primary, Color(0xFF1D4ED8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: AppRadii.xlAll,
              boxShadow: AppShadows.raised(context.isDark),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.sm,
                        vertical: AppSpace.xs,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: AppRadii.smAll,
                      ),
                      child: Text(
                        _category.toUpperCase(),
                        style: context.caption.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.1,
                        ),
                      ),
                    ),
                    Text(
                      'Validity: $_validity',
                      style: context.caption.copyWith(
                        fontSize: 12,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.md),
                Text(
                  _title,
                  style: context.title.copyWith(color: Colors.white),
                ),
                const SizedBox(height: AppSpace.lg),
                Row(
                  children: [
                    _buildFeatureChip(Icons.video_camera_front_rounded, 'Live Lectures'),
                    const SizedBox(width: AppSpace.sm),
                    _buildFeatureChip(Icons.description_rounded, 'Notes & DPPs'),
                    const SizedBox(width: AppSpace.sm),
                    _buildFeatureChip(Icons.quiz_rounded, 'Test Series'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.xl),

          // Coupon Code Section
          Text(
            'Have a Scholarship or Promo Code?',
            style: context.body.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpace.sm),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _couponController,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    hintText: 'Enter your code',
                    prefixIcon: Icon(Icons.confirmation_number_outlined),
                  ),
                ),
              ),
              const SizedBox(width: AppSpace.md),
              ElevatedButton(
                onPressed: _isCheckingCoupon ? null : () => _applyCoupon(),
                child: Text(_isCheckingCoupon ? 'Checking...' : 'Apply'),
              ),
            ],
          ),
          if (_appliedCoupon != null) ...[
            const SizedBox(height: AppSpace.sm),
            Text(
              '✓ Coupon $_appliedCoupon applied: -₹${_discountAmount.toInt()}',
              style: context.label.copyWith(
                color: AppColors.success,
                fontWeight: FontWeight.w700,
              ).tabular,
            ),
          ],
          const SizedBox(height: AppSpace.xl),

          // Payment Methods
          Text(
            'Select Payment Method',
            style: context.body.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpace.md),
          _buildPaymentOption('upi', 'UPI (Google Pay, PhonePe, Paytm)', 'Instant activation with zero processing fees', Icons.qr_code_2_rounded),
          const SizedBox(height: AppSpace.sm),
          _buildPaymentOption('card', 'Credit / Debit Card', 'Visa, MasterCard, RuPay cards accepted', Icons.credit_card_rounded),
          const SizedBox(height: AppSpace.sm),
          _buildPaymentOption('netbanking', 'Net Banking', 'All major Indian banks supported', Icons.account_balance_rounded),
          const SizedBox(height: AppSpace.sm),
          _buildPaymentOption('offline', 'Pay at Offline Center (Ludhiana)', 'Pay fee in cash or card at Gill Rd campus', Icons.storefront_rounded),
          const SizedBox(height: AppSpace.xl),

          // Pricing Summary Table
          AppCard(
            color: palette.inputFill,
            child: Column(
              children: [
                _buildPriceRow('Course / Program Fee', '₹${_rawPrice.toInt()}'),
                if (_discountAmount > 0) ...[
                  const SizedBox(height: AppSpace.sm),
                  _buildPriceRow('Scholarship Discount', '-₹${_discountAmount.toInt()}', isDiscount: true),
                ],
                const SizedBox(height: AppSpace.sm),
                _buildPriceRow('Taxes & GST (18%)', 'Included'),
                const Divider(height: AppSpace.xl),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total Amount Payable:',
                      style: context.subtitle,
                    ),
                    Text(
                      '₹${_finalPrice.toInt()}',
                      // The amount the student is about to pay.
                      style: context.title.copyWith(color: accent).tabular,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.xl),

          // Pay / Enroll Button
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              onPressed: _isProcessing ? null : _handlePayment,
              child: _isProcessing
                  ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                  : Text(
                      _finalPrice == 0 ? 'Activate Free Enrollment' : 'Proceed to Pay ₹${_finalPrice.toInt()}',
                      style: context.label.copyWith(
                        fontSize: 16,
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ).tabular,
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessView() {
    return Center(
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpace.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpace.xl),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_rounded,
                color: AppColors.success,
                size: 72,
              ),
            ),
            const SizedBox(height: AppSpace.xl),
            Text('Enrollment Successful!', style: context.headline),
            const SizedBox(height: AppSpace.sm),
            Text(
              'You have been successfully enrolled into $_title.',
              textAlign: TextAlign.center,
              style: context.bodyMuted,
            ),
            const SizedBox(height: AppSpace.xl),
            AppCard(
              color: context.palette.inputFill,
              child: Column(
                children: [
                  _buildPriceRow('Payment Gateway', 'Razorpay Live'),
                  const SizedBox(height: AppSpace.sm),
                  _buildPriceRow('Razorpay Order ID', _transactionId ?? 'N/A'),
                  const SizedBox(height: AppSpace.sm),
                  _buildPriceRow('Amount Paid', '₹${_finalPrice.toInt()}'),
                  const SizedBox(height: AppSpace.sm),
                  _buildPriceRow('Payment Method', _paymentMethodLabel),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.xl),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => AppNavigator.pop(context),
                child: const Text('Start Learning Now'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.sm,
        vertical: AppSpace.xs,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: AppRadii.smAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 14),
          const SizedBox(width: AppSpace.xs),
          Text(label, style: context.caption.copyWith(color: Colors.white)),
        ],
      ),
    );
  }

  Widget _buildPaymentOption(
    String id,
    String title,
    String subtitle,
    IconData icon,
  ) {
    final isSelected = _selectedPaymentMethod == id;
    final accent = context.colors.primary;
    final quiet = context.palette.textSecondary;

    return AppCard(
      onTap: () => setState(() => _selectedPaymentMethod = id),
      padding: const EdgeInsets.all(AppSpace.md),
      radius: AppRadii.md,
      selected: isSelected,
      child: Row(
        children: [
          Icon(icon, color: isSelected ? accent : quiet),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: context.label.copyWith(fontWeight: FontWeight.w700),
                ),
                Text(subtitle, style: context.caption),
              ],
            ),
          ),
          Icon(
            isSelected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
            color: isSelected ? accent : quiet,
          ),
        ],
      ),
    );
  }

  Widget _buildPriceRow(String label, String value, {bool isDiscount = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: context.label.copyWith(
            fontWeight: FontWeight.w400,
            color: context.palette.textSecondary,
          ),
        ),
        Text(
          value,
          // Amounts and IDs, so the column of figures lines up.
          style: context.label.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: isDiscount ? AppColors.success : null,
          ).tabular,
        ),
      ],
    );
  }
}

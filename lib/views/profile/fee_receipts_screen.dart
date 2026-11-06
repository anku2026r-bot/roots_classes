import 'package:flutter/material.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/app_navigator.dart';
import '../widgets/empty_state.dart';

/// Fee receipts.
///
/// This screen used to list three hardcoded invoices - RC-INV-2025-01
/// (₹12,000, "UPI (PhonePe)"), RC-INV-2025-02 (₹1,499, "Razorpay Online") and
/// RC-INV-2025-03 (₹999, "Offline Center Cash") - all marked Paid, for every
/// student who opened it. They were financial records nobody had, so they are
/// gone. Until the server can serve real ones this screen says it has none.
///
/// TODO(backend): no endpoint serves a student's receipts yet. Needs a route in
/// the style of the existing ones (`ApiConstants.paymentCreateOrder` is
/// '/payment/create-payment'), e.g. GET '/payment/get-receipts', returning per
/// receipt: invoiceNo, paidAt, amountInPaise, currency, status, paymentMode,
/// itemTitle and a server-generated invoice PDF url. Add the ApiConstants
/// entry, a PaymentService method and a controller, then list them here and
/// re-add a refresh that calls that fetch.
class FeeReceiptsScreen extends StatelessWidget {
  const FeeReceiptsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Enrolled Course Fee Receipts',
          style: context.title.copyWith(fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => AppNavigator.pop(context),
        ),
        // The refresh button here showed "Refreshing payment receipts..." and
        // then awaited 350ms without asking the server anything. A button that
        // only pretends to refresh is worse than no button, so it is gone
        // until there is a real fetch to call.
      ),
      body: const SafeArea(
        child: EmptyState(
          icon: Icons.receipt_long_rounded,
          title: 'No receipts yet',
          message:
              'A receipt appears here once a payment has been recorded for '
              'your account.',
        ),
      ),
    );
  }
}

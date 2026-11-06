import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/app_navigator.dart';
import '../widgets/app_card.dart';

class FeeReceiptsScreen extends StatelessWidget {
  const FeeReceiptsScreen({super.key});

  /// The three sample invoices. Built once at compile time now rather than
  /// rebuilt on every frame of a pull-to-refresh.
  static const List<Map<String, String>> _receipts = [
      {
        'title': 'JEE Main & Advanced 2026 Batch',
        'invoiceNo': 'RC-INV-2025-01',
        'date': '12 Jan 2025',
        'amount': '₹12,000',
        'status': 'Paid',
        'mode': 'UPI (PhonePe)',
      },
      {
        'title': 'All-India Mock Test Series 2025',
        'invoiceNo': 'RC-INV-2025-02',
        'date': '18 Feb 2025',
        'amount': '₹1,499',
        'status': 'Paid',
        'mode': 'Razorpay Online',
      },
      {
        'title': 'Board Booster Class 12 Physics Package',
        'invoiceNo': 'RC-INV-2025-03',
        'date': '05 Mar 2025',
        'amount': '₹999',
        'status': 'Paid',
        'mode': 'Offline Center Cash',
      },
  ];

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
        actions: [
          IconButton(
            tooltip: 'Refresh Receipts',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () async {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Refreshing payment receipts...'), duration: Duration(milliseconds: 600)),
              );
              await Future.delayed(const Duration(milliseconds: 350));
            },
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: context.colors.primary,
          onRefresh: () async {
            await Future.delayed(const Duration(milliseconds: 350));
          },
          child: ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSpace.xl),
          itemCount: _receipts.length,
          separatorBuilder: (context, index) => const SizedBox(height: AppSpace.lg),
          itemBuilder: (context, index) {
            final r = _receipts[index];
            return AppCard(
              padding: const EdgeInsets.all(AppSpace.lg),
              radius: AppRadii.xl,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const AppBadge(
                        label: 'PAYMENT VERIFIED',
                        color: AppColors.success,
                      ),
                      Text(
                        r['amount']!,
                        style: context.subtitle
                            .copyWith(
                              fontWeight: FontWeight.bold,
                              color: context.colors.primary,
                            )
                            .tabular,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.md),
                  Text(
                    r['title']!,
                    style: context.body.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: AppSpace.sm),
                  Text(
                    'Invoice #${r['invoiceNo']} • Paid on ${r['date']} via ${r['mode']}',
                    style: context.caption.tabular,
                  ),
                  const SizedBox(height: AppSpace.lg),
                  const Divider(height: 1),
                  const SizedBox(height: AppSpace.md),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          side: const BorderSide(color: AppColors.primary),
                          shape: RoundedRectangleBorder(borderRadius: AppRadii.smAll),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpace.lg,
                            vertical: AppSpace.sm,
                          ),
                        ),
                        icon: const Icon(Icons.download_rounded, size: 16),
                        label: Text(
                          'Download PDF Invoice',
                          style: context.caption.copyWith(fontWeight: FontWeight.bold),
                        ),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Downloading Tax Invoice #${r['invoiceNo']}...'),
                              backgroundColor: AppColors.success,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    ),
  );
}
}

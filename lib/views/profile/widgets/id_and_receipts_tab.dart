import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import 'profile_tiles.dart';

/// Tab 2 of the profile: the digital ID pass, fee receipts and the
/// official-documents list.
class IdAndReceiptsTab extends StatelessWidget {
  final VoidCallback onShowIdCard;
  final VoidCallback onShowReceipts;

  const IdAndReceiptsTab({
    super.key,
    required this.onShowIdCard,
    required this.onShowReceipts,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: ProfileActionTile(
                title: 'Digital ID Pass',
                value: 'Campus Pass',
                subtitle: 'QR Entry & Attendance',
                icon: Icons.badge_rounded,
                color: const Color(0xFF059669),
                onTap: onShowIdCard,
              ),
            ),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: ProfileActionTile(
                title: 'Fee Receipts',
                value: 'Payment History',
                subtitle: 'Official Invoices & Dues',
                icon: Icons.receipt_long_rounded,
                color: const Color(0xFFD97706),
                onTap: onShowReceipts,
              ),
            ),
          ],
        ),

        const SizedBox(height: AppSpace.lg),

        // Documents & ID Cards Section
        ProfileSectionCard(
          title: 'Official Documents & ID Pass',
          icon: Icons.assignment_ind_rounded,
          children: [
            ProfileDocumentTile(
              icon: Icons.badge_rounded,
              iconColor: const Color(0xFF0078FF),
              title: 'Digital Student Identity Card',
              subtitle: 'Official barcode & QR access card for Ludhiana Center',
              actionLabel: 'View ID',
              onTap: onShowIdCard,
            ),
            const SizedBox(height: AppSpace.md),
            ProfileDocumentTile(
              icon: Icons.receipt_long_rounded,
              iconColor: const Color(0xFFD97706),
              title: 'Course Fee Receipts & Invoices',
              subtitle: 'Download official admission & installment fee receipts',
              actionLabel: 'Receipts',
              onTap: onShowReceipts,
            ),
            const SizedBox(height: AppSpace.md),
            ProfileDocumentTile(
              icon: Icons.military_tech_rounded,
              iconColor: const Color(0xFFF59E0B),
              title: 'RSAT 2025 Scholarship Certificate',
              subtitle: '100% Tuition Fee Waiver Authorization Letter',
              actionLabel: 'Download',
              actionIcon: Icons.download_rounded,
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Downloading RSAT Scholarship Letter...'),
                    backgroundColor: AppColors.success,
                  ),
                );
              },
            ),
          ],
        ),
      ],
    );
  }
}

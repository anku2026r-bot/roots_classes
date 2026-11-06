import 'package:flutter/material.dart';
import '../../../core/theme/app_tokens.dart';
import 'profile_tiles.dart';

/// Tab 2 of the profile: the digital ID pass, fee receipts and the
/// documents list.
///
/// An "RSAT 2025 Scholarship Certificate / 100% Tuition Fee Waiver
/// Authorization Letter" row used to sit at the bottom with a Download button
/// that showed a success message and produced no file. It is gone: no account
/// field says who holds that award, and there was nothing to download.
///
/// TODO(backend): to list a student's documents the server would need to send
/// them per student - e.g. a `documents` list of { title, kind, issuedAt, url }
/// on the profile response - and the app would then download from `url`
/// instead of claiming it had.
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
                // Said "QR Entry & Attendance". The card carries no QR code
                // and the app records no attendance.
                subtitle: 'Name, ID & programme',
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
                // Said "Official Invoices & Dues". Nothing here tracks dues.
                subtitle: 'Recorded payments',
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
              // Said "Official barcode & QR access card for Ludhiana Center".
              // The barcode was decorative and has been removed, there is no
              // QR code, and no account field names a centre.
              subtitle: 'Your name, ID and programme',
              actionLabel: 'View ID',
              onTap: onShowIdCard,
            ),
            const SizedBox(height: AppSpace.md),
            ProfileDocumentTile(
              icon: Icons.receipt_long_rounded,
              iconColor: const Color(0xFFD97706),
              title: 'Course Fee Receipts & Invoices',
              // Said "Download official admission & installment fee
              // receipts". Nothing downloads, and the screen has no receipts
              // to show until the server serves them.
              subtitle: 'Payments recorded on your account',
              actionLabel: 'Receipts',
              onTap: onShowReceipts,
            ),
          ],
        ),
      ],
    );
  }
}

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
    return Row(
      children: [
        Expanded(
          child: ProfileActionTile(
            title: 'Digital ID Pass',
            value: 'Campus Pass',
            subtitle: 'Name, ID & course',
            icon: Icons.badge_rounded,
            color: const Color(0xFF059669),
            onTap: onShowIdCard,
          ),
        ),
        const SizedBox(width: AppSpace.sm),
        Expanded(
          child: ProfileActionTile(
            title: 'Fee Receipts',
            value: 'Payment History',
            subtitle: 'Recorded payments',
            icon: Icons.receipt_long_rounded,
            color: const Color(0xFFD97706),
            onTap: onShowReceipts,
          ),
        ),
      ],
    );
  }
}

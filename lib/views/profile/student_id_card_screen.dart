import 'package:flutter/material.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/app_navigator.dart';

/// The student's identity card.
///
/// Everything on this card now comes from the signed-in account. Three things
/// that did not were removed:
///  * "Academic Year 2025 - 2026" was hardcoded and would have been wrong from
///    April 2026. It is worked out from today's date instead.
///  * A row of 32 black bars drawn to look like a barcode. It encoded nothing,
///    so it could not be scanned at a gate - it just looked like it could.
///  * "Campus: Ludhiana Flagship Center", which was printed for every student
///    whether or not they attend there. There is no campus field on the
///    account.
/// The share and "Download ID Card (PDF)" buttons are gone too: both showed a
/// success message after a delay without producing or sharing a file.
class StudentIdCardScreen extends StatelessWidget {
  final String studentName;

  /// The account's own identifier. Null or empty when we do not have one, in
  /// which case the ID line is left off the card rather than filled in.
  final String? studentId;
  final String? course;
  final String? className;
  final String? phone;

  const StudentIdCardScreen({
    super.key,
    required this.studentName,
    this.studentId,
    this.course,
    this.className,
    this.phone,
  });

  /// The Indian academic year runs April to March, so a date in January 2027
  /// still belongs to the year that started in April 2026.
  static String academicYearFor(DateTime date) {
    final startYear = date.month >= 4 ? date.year : date.year - 1;
    return '$startYear - ${startYear + 1}';
  }

  @override
  Widget build(BuildContext context) {
    // Only the rows we actually have a value for.
    final rows = <({String label, String value})>[
      if (course != null && course!.isNotEmpty)
        (label: 'Target Course', value: course!),
      if (className != null && className!.isNotEmpty)
        (label: 'Class / Batch', value: className!),
      if (phone != null && phone!.isNotEmpty)
        (label: 'Registered Contact', value: phone!),
      (label: 'Academic Year', value: academicYearFor(DateTime.now())),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Student Identity Card',
          style: context.title.copyWith(fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => AppNavigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpace.xl),
          child: Column(
            children: [
              // Digital ID Card
              Center(
                child: Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(maxWidth: 360),
                  decoration: BoxDecoration(
                    borderRadius: AppRadii.xlAll,
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0F172A), Color(0xFF1E3A8A), Color(0xFF172554)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: AppShadows.raised(context.isDark),
                  ),
                  child: Column(
                    children: [
                      // Header
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpace.xl,
                          vertical: AppSpace.lg,
                        ),
                        decoration: const BoxDecoration(
                          color: Color(0xFF2563EB),
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(AppRadii.xl),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(AppSpace.sm),
                              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                              child: const Icon(Icons.school_rounded, color: Color(0xFF2563EB), size: 20),
                            ),
                            const SizedBox(width: AppSpace.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'ROOTS CLASSES',
                                    style: context.label.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                  Text(
                                    'STUDENT IDENTITY CARD',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.caption.copyWith(
                                      color: Colors.white.withValues(alpha: 0.85),
                                      letterSpacing: 0.8,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Card Body
                      Padding(
                        padding: const EdgeInsets.all(AppSpace.xl),
                        child: Column(
                          children: [
                            CircleAvatar(
                              radius: 44,
                              backgroundColor: const Color(0xFF3B82F6),
                              child: Text(
                                studentName.isNotEmpty ? studentName[0].toUpperCase() : 'S',
                                style: context.display.copyWith(color: Colors.white),
                              ),
                            ),
                            const SizedBox(height: AppSpace.lg),
                            Text(
                              studentName,
                              textAlign: TextAlign.center,
                              style: context.subtitle.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            // No account id, no ID line - it used to be
                            // truncated to 12 characters, which made it stop
                            // matching the real one.
                            if (studentId != null && studentId!.isNotEmpty) ...[
                              const SizedBox(height: AppSpace.xs),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpace.sm,
                                  vertical: AppSpace.xxs,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.15),
                                  borderRadius: AppRadii.smAll,
                                ),
                                child: Text(
                                  'ID: ${studentId!}',
                                  textAlign: TextAlign.center,
                                  style: context.caption
                                      .copyWith(color: Colors.white70, fontWeight: FontWeight.w600)
                                      .tabular,
                                ),
                              ),
                            ],
                            const SizedBox(height: AppSpace.xl),
                            const Divider(color: Colors.white24, height: 1),
                            const SizedBox(height: AppSpace.lg),

                            for (var i = 0; i < rows.length; i++) ...[
                              if (i > 0) const SizedBox(height: AppSpace.sm),
                              _buildRow(context, rows[i].label, rows[i].value),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRow(BuildContext context, String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: context.caption.copyWith(color: Colors.white70)),
        const SizedBox(width: AppSpace.sm),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: context.caption
                .copyWith(color: Colors.white, fontWeight: FontWeight.bold)
                .tabular,
          ),
        ),
      ],
    );
  }
}

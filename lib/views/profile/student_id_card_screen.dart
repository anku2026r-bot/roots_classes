import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/app_navigator.dart';

class StudentIdCardScreen extends StatelessWidget {
  final String studentName;
  final String studentId;
  final String course;
  final String className;
  final String phone;

  const StudentIdCardScreen({
    super.key,
    required this.studentName,
    required this.studentId,
    required this.course,
    required this.className,
    required this.phone,
  });

  @override
  Widget build(BuildContext context) {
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
        actions: [
          IconButton(
            tooltip: 'Refresh ID Card',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () async {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Refreshing student ID card...'), duration: Duration(milliseconds: 600)),
              );
              await Future.delayed(const Duration(milliseconds: 350));
            },
          ),
          IconButton(
            icon: const Icon(Icons.share_rounded),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Sharing Student ID Card...'),
                  backgroundColor: AppColors.primary,
                ),
              );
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
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSpace.xl),
            child: Column(
            children: [
              // Premium Digital ID Card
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
                                    'OFFICIAL STUDENT IDENTITY CARD',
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
                                'ID: ${studentId.length > 12 ? studentId.substring(0, 12) : studentId}',
                                style: context.caption
                                    .copyWith(color: Colors.white70, fontWeight: FontWeight.w600)
                                    .tabular,
                              ),
                            ),
                            const SizedBox(height: AppSpace.xl),
                            const Divider(color: Colors.white24, height: 1),
                            const SizedBox(height: AppSpace.lg),

                            _buildRow(context, 'Target Course', course),
                            const SizedBox(height: AppSpace.sm),
                            _buildRow(context, 'Class / Batch', className),
                            const SizedBox(height: AppSpace.sm),
                            _buildRow(context, 'Registered Contact', phone),
                            const SizedBox(height: AppSpace.sm),
                            _buildRow(context, 'Campus', 'Ludhiana Flagship Center'),
                            const SizedBox(height: AppSpace.sm),
                            _buildRow(context, 'Academic Year', '2025 - 2026'),
                            const SizedBox(height: AppSpace.xl),

                            // Simulated Barcode
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpace.lg,
                                vertical: AppSpace.sm,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: AppRadii.smAll,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: List.generate(
                                  32,
                                  (i) => Container(
                                    margin: const EdgeInsets.symmetric(horizontal: 1.5),
                                    width: i % 3 == 0 ? 3 : (i % 2 == 0 ? 2 : 1),
                                    height: 32,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpace.xxl),

              // Action Buttons
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: AppRadii.mdAll),
                    ),
                    icon: const Icon(Icons.download_rounded),
                    label: Text(
                      'Download ID Card (PDF)',
                      style: context.body.copyWith(fontWeight: FontWeight.bold),
                    ),
                    onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Student ID Card downloaded to your Device storage.'),
                        backgroundColor: AppColors.success,
                      ),
                    );
                  },
                ),
              ),
            ),
            ],
          ),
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

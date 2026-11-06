import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/app_navigator.dart';
import '../widgets/app_card.dart';

class EmailVerificationHelpScreen extends StatefulWidget {
  const EmailVerificationHelpScreen({super.key});

  @override
  State<EmailVerificationHelpScreen> createState() => _EmailVerificationHelpScreenState();
}

class _EmailVerificationHelpScreenState extends State<EmailVerificationHelpScreen> {
  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final email = auth.currentUser?.email ?? 'your email';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Email Verification Status'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpace.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header Card
              AppCard(
                padding: const EdgeInsets.all(AppSpace.xl),
                radius: AppRadii.xl,
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppSpace.lg),
                      decoration: BoxDecoration(
                        color: Colors.amber.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.pending_actions_rounded,
                        color: Colors.amber,
                        size: 40,
                      ),
                    ),
                    const SizedBox(height: AppSpace.lg),
                    Text('Verification Incomplete', style: context.title),
                    const SizedBox(height: AppSpace.sm),
                    Text(
                      'Your registered email address:\n$email\nhas not yet been confirmed.',
                      textAlign: TextAlign.center,
                      style: context.bodyMuted,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpace.xl),

              // Checklist & Tips
              Text('Troubleshooting Checklist', style: context.subtitle),
              const SizedBox(height: AppSpace.md),
              _buildCheckItem(
                icon: Icons.mark_email_read_outlined,
                title: 'Check Spam or Junk Folder',
                desc: 'Verification links can sometimes land in spam or promotions tabs.',
              ),
              const SizedBox(height: AppSpace.md),
              _buildCheckItem(
                icon: Icons.timer_outlined,
                title: 'Code Validity',
                desc: 'The 6-digit confirmation code remains active for 15 minutes.',
              ),
              const SizedBox(height: AppSpace.md),
              _buildCheckItem(
                icon: Icons.spellcheck_rounded,
                title: 'Verify Spelling',
                desc: 'Make sure your entered email address has no typographical errors.',
              ),
              const SizedBox(height: AppSpace.xl),

              // The "Simulate Email Link Click (Instant Verify)" button used
              // to live here. It verified the student's email with an empty
              // code, which defeated email verification entirely.
              OutlinedButton.icon(
                onPressed: () => AppNavigator.pop(context),
                icon: const Icon(Icons.arrow_back_rounded, size: 18),
                label: const Text('Back to Code Entry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCheckItem({
    required IconData icon,
    required String title,
    required String desc,
  }) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpace.md),
      radius: AppRadii.md,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22, color: context.colors.primary),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: context.label.copyWith(fontSize: 14),
                ),
                const SizedBox(height: AppSpace.xxs),
                Text(desc, style: context.caption.copyWith(fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

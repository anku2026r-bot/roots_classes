import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../auth/login_screen.dart';

/// Lets a student permanently delete their own account.
class DeleteAccountScreen extends StatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  static const _confirmWord = 'DELETE';
  static const _deleted = [
    'Your profile, contact details and login',
    'Your test attempts and results',
    'Your course progress and free enrolments',
    'Your scholarship application',
  ];

  final _confirmController = TextEditingController();
  bool _isDeleting = false;
  String? _error;

  @override
  void dispose() {
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _isDeleting = true;
      _error = null;
    });

    final error = await context.read<AuthController>().deleteAccount();
    if (!mounted) return;

    if (error != null) {
      setState(() {
        _isDeleting = false;
        _error = error;
      });
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Your account has been deleted.')),
    );
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final email = context.select<AuthController, String?>((a) => a.currentUser?.email);
    final canDelete =
        !_isDeleting && _confirmController.text.trim() == _confirmWord;

    return PopScope(
      canPop: !_isDeleting,
      child: Scaffold(
        appBar: AppBar(title: const Text('Delete Account')),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(AppSpace.lg),
            children: [
              Text(
                email == null
                    ? 'This permanently deletes your account.'
                    : 'This permanently deletes the account $email.',
                style: context.subtitle,
              ),
              const SizedBox(height: AppSpace.md),
              Text('What is deleted', style: context.label),
              const SizedBox(height: AppSpace.xs),
              for (final item in _deleted) Text('• $item', style: context.body),
              const SizedBox(height: AppSpace.md),
              Text(
                'You will lose access to anything you bought. Records of past '
                'payments are kept as the law requires, without your name, '
                'email or phone number.',
                style: context.body,
              ),
              const SizedBox(height: AppSpace.lg),
              TextField(
                controller: _confirmController,
                enabled: !_isDeleting,
                autocorrect: false,
                enableSuggestions: false,
                textCapitalization: TextCapitalization.characters,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Type $_confirmWord to confirm',
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: AppSpace.sm),
                Text(
                  _error!,
                  style: context.body.copyWith(color: AppColors.error),
                ),
              ],
              const SizedBox(height: AppSpace.lg),
              SizedBox(
                height: AppSizes.button,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.error,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: canDelete ? _delete : null,
                  child: _isDeleting
                      ? const SizedBox.square(
                          dimension: 22,
                          child: CircularProgressIndicator(strokeWidth: 2.5),
                        )
                      : const Text('Delete My Account'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

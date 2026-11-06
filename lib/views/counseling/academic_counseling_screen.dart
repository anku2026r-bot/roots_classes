import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/app_navigator.dart';

/// Academic counselling and the RSAT scholarship test.
///
/// This screen used to be a booking form. A student entered their name, phone
/// number, email, target stream and a preferred slot, pressed "Submit
/// Counseling Request", and `_handleSubmit` set one boolean and showed
/// "Request Submitted Successfully! Our senior academic counselor will call you
/// at `<their number>` during your preferred slot." Nothing was sent. No
/// counsellor had the number, no slot was held, and no call was ever going to
/// come - the student's details went no further than the widget's own state.
///
/// There is no route to book a counselling slot (see `api_constants.dart`), so
/// the form is gone rather than collecting a phone number it then drops. The
/// screen now says so and gives the centre's own number, which a counsellor
/// answers today.
///
/// TODO(backend): bring the form back once the server can take a booking. It
/// needs `POST /counseling/request` (name, phone, optional email, target
/// stream, preferred slot) and, if slots are limited, `GET /counseling/slots`
/// so the app offers only slots that are actually free. Add both to
/// `ApiConstants` and wire the form to a service in `lib/services/` - do not
/// re-add a local-only form.
class AcademicCounselingScreen extends StatelessWidget {
  final String? initialStream;

  const AcademicCounselingScreen({
    super.key,
    this.initialStream,
  });

  @override
  Widget build(BuildContext context) {
    final stream = initialStream?.trim() ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Academic Counseling & RSAT'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => AppNavigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpace.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Card
              Container(
                padding: const EdgeInsets.all(AppSpace.lg),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: context.isDark
                        ? [const Color(0xFF1E3A8A), context.palette.background]
                        : const [AppColors.primary, Color(0xFF1D4ED8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: AppRadii.xlAll,
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppSpace.md),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.school_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: AppSpace.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '1-on-1 Academic Counseling',
                            style: context.subtitle.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: AppSpace.xs),
                          Text(
                            'Roots Classes runs free counselling sessions and '
                            'the RSAT scholarship test from its Ludhiana '
                            'centre.',
                            style: context.caption.copyWith(
                              color: Colors.white.withValues(alpha: 0.85),
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpace.xl),

              Text(
                'You cannot book a session in the app yet',
                style: context.title,
              ),
              const SizedBox(height: AppSpace.sm),
              Text(
                'The app has no way to send a booking to the centre, so there '
                'is no form here. If it had one, your name and number would '
                'stay on your phone, no slot would be held, and no counsellor '
                'would call.',
                style: context.bodyMuted.copyWith(height: 1.45),
              ),
              const SizedBox(height: AppSpace.md),
              Text(
                'Book it directly instead. The centre answers on the number '
                'below and will fix a slot with you on the call.',
                style: context.bodyMuted.copyWith(height: 1.45),
              ),

              if (stream.isNotEmpty) ...[
                const SizedBox(height: AppSpace.lg),
                Row(
                  children: [
                    Icon(
                      Icons.menu_book_rounded,
                      size: 18,
                      color: context.palette.textSecondary,
                    ),
                    const SizedBox(width: AppSpace.sm),
                    Expanded(
                      child: Text(
                        'Ask about: $stream',
                        style: context.label.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: AppSpace.xl),
              const _CentreContactSection(),
            ],
          ),
        ),
      ),
    );
  }
}

/// The centre's real phone number and email, with a tap that copies either one.
///
/// Copying is the whole action, and it is the honest one: the app has no
/// package that can open the phone dialler, WhatsApp or an email app, and
/// adding one is a separate decision. So the number is shown in full, the tap
/// puts it on the clipboard, and the snackbar says exactly that - no
/// "Dialing..." message for a call that never starts.
class _CentreContactSection extends StatelessWidget {
  const _CentreContactSection();

  // The centre's published details, the same ones shown on the offline centre
  // screen and in the drawer.
  static const String _phone = '+91 98775-15330';
  static const String _email = 'rootsclasses1313@gmail.com';

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Contact the centre', style: context.subtitle),
        const SizedBox(height: AppSpace.md),
        _ContactRow(
          icon: Icons.phone_in_talk_rounded,
          color: const Color(0xFF10B981),
          label: 'Call or WhatsApp',
          value: _phone,
          copyMessage: 'Phone number copied. Paste it into your phone or '
              'WhatsApp to reach the centre.',
        ),
        const SizedBox(height: AppSpace.md),
        _ContactRow(
          icon: Icons.email_rounded,
          color: const Color(0xFF2563EB),
          label: 'Email the institute',
          value: _email,
          copyMessage: 'Email address copied. Paste it into your email app.',
        ),
      ],
    );
  }
}

class _ContactRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;
  final String copyMessage;

  const _ContactRow({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    required this.copyMessage,
  });

  Future<void> _copy(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: value));
    messenger.showSnackBar(SnackBar(content: Text(copyMessage)));
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _copy(context),
      borderRadius: AppRadii.mdAll,
      child: Container(
        padding: const EdgeInsets.all(AppSpace.md),
        decoration: BoxDecoration(
          color: context.palette.inputFill,
          borderRadius: AppRadii.mdAll,
          border: Border.all(color: context.palette.border),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpace.sm),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: context.caption),
                  const SizedBox(height: AppSpace.xxs),
                  // A phone number lines up better with tabular figures.
                  Text(
                    value,
                    style: context.label
                        .copyWith(fontWeight: FontWeight.w700)
                        .tabular,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpace.sm),
            Icon(
              Icons.copy_rounded,
              size: 18,
              color: context.palette.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

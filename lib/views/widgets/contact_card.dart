import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/contact.dart';
import 'menu_card.dart';

/// Call, WhatsApp and email, the same on every screen that offers help.
class ContactCard extends StatelessWidget {
  /// Adds a row that opens the centre in Maps.
  final bool showDirections;

  const ContactCard({super.key, this.showDirections = false});

  @override
  Widget build(BuildContext context) {
    return MenuCard(
      rows: [
        MenuRow(
          icon: Icons.call_rounded,
          color: AppColors.primary,
          title: 'Call us',
          subtitle: Contact.phone,
          onTap: () => Contact.call(context),
        ),
        MenuRow(
          icon: Icons.chat_rounded,
          color: const Color(0xFF16A34A),
          title: 'WhatsApp',
          subtitle: 'Send a message',
          onTap: () => Contact.whatsApp(context),
        ),
        MenuRow(
          icon: Icons.mail_rounded,
          color: const Color(0xFFD97706),
          title: 'Email',
          subtitle: Contact.email,
          onTap: () => Contact.mail(context),
        ),
        if (showDirections)
          MenuRow(
            icon: Icons.location_on_rounded,
            color: AppColors.error,
            title: 'Directions',
            subtitle: Contact.address,
            onTap: () => Contact.directions(context),
          ),
      ],
    );
  }
}

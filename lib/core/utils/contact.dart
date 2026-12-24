import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

/// The centre's published contact details, and the ways to open them.
class Contact {
  Contact._();

  static const String phone = '+91 98775-15330';
  static const String email = 'rootsclasses1313@gmail.com';
  static const String address = 'Gill Road, opposite ITI College, Ludhiana';

  static Future<void> call(BuildContext context) =>
      _open(context, Uri(scheme: 'tel', path: '+919877515330'), phone);

  static Future<void> whatsApp(BuildContext context) =>
      _open(context, Uri.parse('https://wa.me/919877515330'), phone);

  static Future<void> mail(BuildContext context) =>
      _open(context, Uri(scheme: 'mailto', path: email), email);

  static Future<void> directions(BuildContext context) => _open(
        context,
        Uri.https('www.google.com', '/maps/search/', {
          'api': '1',
          'query': 'Roots Classes, $address',
        }),
        address,
      );

  /// Opens another app. With none to open it, [fallback] is copied instead, so
  /// the tap is never wasted.
  static Future<void> _open(
    BuildContext context,
    Uri uri,
    String fallback,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    } catch (_) {}
    await Clipboard.setData(ClipboardData(text: fallback));
    messenger.showSnackBar(SnackBar(content: Text('Copied: $fallback')));
  }
}

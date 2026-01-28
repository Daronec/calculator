import 'dart:async';

import 'package:url_launcher/url_launcher.dart' as url_launcher;
import 'package:url_launcher/url_launcher_string.dart';

/// Утилита для открытия URL.
class UrlLaunchUtil {
  /// Открыть URL.
  static void launchUrl(String url, [url_launcher.LaunchMode? mode]) {
    final uri = Uri.tryParse(url);
    if (uri == null) return;

    unawaited(
      url_launcher.launchUrl(
        uri,
        mode: mode ?? url_launcher.LaunchMode.platformDefault,
      ),
    );
  }

  /// Opens system phone call application.
  static Future<void> launchPhoneUrl(String phoneNumber) async {
    final telUri = Uri(scheme: 'tel', path: '+$phoneNumber');

    final canLaunch = await url_launcher.canLaunchUrl(telUri);

    if (!canLaunch) return;

    await url_launcher.launchUrl(telUri);
  }

  /// Opens system email application.
  static Future<void> launchEmailUrl({
    required String email,
    String? cc,
    String? subject,
    String? body,
  }) async {
    final queryParameters = {
      if (subject != null) 'subject': subject,
      if (body != null) 'body': body,
      if (cc != null) 'cc': cc,
    };

    final emailUri = Uri(
      scheme: 'mailto',
      path: email,
      queryParameters: queryParameters,
    );

    final rawUrl = emailUri.toString().replaceAll('+', '%20');

    final canLaunch = await url_launcher.canLaunchUrl(emailUri);

    if (!canLaunch) return;

    await launchUrlString(rawUrl);
  }
}

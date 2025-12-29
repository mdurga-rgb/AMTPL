import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:url_launcher/url_launcher.dart' as url_launcher;
import 'url_launcher_helper_stub.dart'
    if (dart.library.html) 'url_launcher_helper_web.dart' as web_helper;
class UrlLauncherHelper {
  static Future<void> launchUrl(String url) async {
    if (kIsWeb) {
      web_helper.launchUrlWeb(url);
    } else {
      final uri = Uri.tryParse(url);
      if (uri == null) {
        throw Exception('Invalid URL format: $url');
      }
      try {
        bool launched = false;
        try {
          launched = await url_launcher.launchUrl(
            uri,
            mode: url_launcher.LaunchMode.platformDefault,
          );
        } catch (e) {
          launched = await url_launcher.launchUrl(
            uri,
            mode: url_launcher.LaunchMode.externalApplication,
          );
        }
        if (!launched) {
          throw Exception('Could not launch URL: $url');
        }
      } catch (e) {
        throw Exception('Failed to launch URL: $e');
      }
    }
  }
}
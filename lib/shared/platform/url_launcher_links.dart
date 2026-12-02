import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

import '../foundation/external_links.dart';

/// Opens the first-party PDF. On the web, retain the current Hosting origin
/// so preview deployments open their own copy of the article.
Future<bool> openPublicArticle(Uri publicOrigin) {
  final origin = kIsWeb ? Uri.base : publicOrigin;
  // Flutter's development server serves the file directly without Hosting's
  // rewrite rules.
  final path = kIsWeb && kDebugMode
      ? '/articles/measuring-repeatability.pdf'
      : '/article';
  return launchUrl(
    origin.resolve(path),
    mode: LaunchMode.externalApplication,
    webOnlyWindowName: '_blank',
  );
}

/// An external link launcher that checks destinations before handing them to
/// the platform.
final class UrlLauncherLinks implements ExternalLinks {
  /// Creates a launcher that refuses URLs outside [policy].
  const UrlLauncherLinks({required this.policy});
  final ExternalLinkPolicy policy;
  @override
  Future<bool> open(Uri uri) async {
    if (!policy.permits(uri)) {
      return false;
    }
    return launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
      webOnlyWindowName: '_blank',
    );
  }
}

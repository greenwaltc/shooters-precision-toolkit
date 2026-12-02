import 'package:bramwells_precision_test_kit/shared/platform/url_launcher_links.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/test_configuration.dart';

void main() {
  testWidgets('opens the hosted PDF in the platform browser', skip: kIsWeb, (
    tester,
  ) async {
    const launcher = MethodChannel('plugins.flutter.io/url_launcher');
    final messenger = tester.binding.defaultBinaryMessenger;
    final urls = <String>[];
    messenger.setMockMethodCallHandler(launcher, (call) async {
      expect(call.method, 'launch');
      expect(call.arguments, containsPair('useWebView', false));
      urls.add(call.arguments['url'] as String);
      return true;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(launcher, null));

    expect(
      await openPublicArticle(testConfig(emulators: true).hostedOrigin),
      isTrue,
    );
    expect(
      await openPublicArticle(testConfig(environment: 'prod').hostedOrigin),
      isTrue,
    );
    expect(urls, [
      'https://dev.bramwelltest.com/article',
      'https://bramwelltest.com/article',
    ]);
  });
}

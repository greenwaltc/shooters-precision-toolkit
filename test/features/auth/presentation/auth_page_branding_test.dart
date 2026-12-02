import 'package:bramwells_precision_test_kit/features/auth/api/auth_repository.dart';
import 'package:bramwells_precision_test_kit/features/auth/data/auth_service.dart';
import 'package:bramwells_precision_test_kit/features/auth/presentation/auth_page.dart';
import 'package:bramwells_precision_test_kit/shared/ui/app_atmosphere.dart';
import 'package:bramwells_precision_test_kit/shared/ui/app_brand_bar.dart';
import 'package:clock/clock.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../../../support/fake_auth.dart';
import '../../../support/test_configuration.dart';

class _Auth extends Fake implements FirebaseAuth {
  @override
  User? get currentUser => null;
}

void main() {
  for (final size in [
    const Size(280, 653),
    const Size(390, 844),
    const Size(844, 390),
    const Size(1440, 900),
  ]) {
    for (final verification in [false, true]) {
      testWidgets('auth branding at $size, verification=$verification', (
        tester,
      ) async {
        rootBundle.clear();
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
        tester.platformDispatcher.textScaleFactorTestValue = 2.0;
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await pumpConfiguredWidget(
          tester,
          Provider<AuthRepository>.value(
            value: AuthService(
              _Auth(),
              sessions: FakeAuthSessionPolicy(),
              returnOrigin: Uri.parse('http://127.0.0.1:7357'),
              emailCooldown: const Duration(seconds: 60),
              clock: const Clock(),
            ),
            child: AuthPage(
              contactBuilder: (_) => const Text('Contact fixture'),
              verification: verification,
            ),
          ),
        );
        await tester.pumpAndSettle(
          const Duration(milliseconds: 100),
          EnginePhase.sendSemanticsUpdate,
          const Duration(seconds: 5),
        );
        expect(find.byType(AppAtmosphere), findsOneWidget);
        expect(find.byType(ProjectsBannerAppBar), findsOneWidget);
        expect(find.byType(AppBrandLogo), findsOneWidget);
        if (find.byTooltip('Read the Article').evaluate().isEmpty) {
          await tester.tap(find.byTooltip('Menu'));
          await tester.pumpAndSettle();
          expect(find.text('Read the Article'), findsOneWidget);
          expect(find.byIcon(Icons.picture_as_pdf_outlined), findsOneWidget);
          Navigator.of(tester.element(find.text('Read the Article'))).pop();
          await tester.pumpAndSettle();
        } else {
          expect(find.byTooltip('Read the Article'), findsOneWidget);
        }
        if (verification && find.byTooltip('Sign out').evaluate().isEmpty) {
          await tester.tap(find.byTooltip('Menu'));
          await tester.pumpAndSettle(
            const Duration(milliseconds: 100),
            EnginePhase.sendSemanticsUpdate,
            const Duration(seconds: 5),
          );
          expect(find.text('Sign out'), findsOneWidget);
          Navigator.of(tester.element(find.text('Sign out'))).pop();
          await tester.pumpAndSettle(
            const Duration(milliseconds: 100),
            EnginePhase.sendSemanticsUpdate,
            const Duration(seconds: 5),
          );
        } else {
          expect(
            find.byTooltip('Sign out'),
            verification ? findsOneWidget : findsNothing,
          );
        }
        expect(tester.takeException(), isNull);

        if (!verification) {
          final toggle = find.widgetWithText(TextButton, 'Create an account');
          await tester.ensureVisible(toggle);
          await tester.tap(toggle);
          await tester.pumpAndSettle(
            const Duration(milliseconds: 100),
            EnginePhase.sendSemanticsUpdate,
            const Duration(seconds: 5),
          );
          expect(find.text('Confirm password'), findsOneWidget);
          expect(find.byType(AppAtmosphere), findsOneWidget);
          expect(find.byType(ProjectsBannerAppBar), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
        // Cancel the page's cooldown timer before ending the test.
        await pumpConfiguredWidget(tester, const SizedBox.shrink());
      });
    }
  }
}

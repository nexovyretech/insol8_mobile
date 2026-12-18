import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:insol8_mobile/constants/legal_documents.dart';
import 'package:insol8_mobile/pages/auth/forgot_password/forgot_password_page.dart';
import 'package:insol8_mobile/pages/auth/get_started_page.dart';
import 'package:insol8_mobile/pages/auth/login_page.dart';
import 'package:insol8_mobile/pages/auth/login_widgets.dart';
import 'package:insol8_mobile/pages/auth/signup/sign_up_screen.dart';
import 'package:insol8_mobile/pages/legal/legal_document_page.dart';
import 'package:insol8_mobile/services/auth_repository.dart';
import 'package:insol8_mobile/theme/app_theme.dart';
import 'package:insol8_mobile/widgets/auth/signup_progress.dart';

// The auth screens on common narrow phones. An overflow is reported as an
// exception during layout, which fails the test.

const _auth = UnconfiguredAuthRepository();
const _sizes = [Size(320, 568), Size(360, 800), Size(402, 874)];

Future<void> _pump(WidgetTester tester, Widget screen, Size size) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(theme: AppTheme.light, home: screen));
  await tester.pump();
}

void main() {
  for (final size in _sizes) {
    final label = '${size.width.toInt()}x${size.height.toInt()}';

    for (final (name, screen) in <(String, Widget)>[
      ('get started', const GetStartedPage()),
      ('log in', const LoginPage(authRepository: _auth)),
      ('forgot password', const ForgotPasswordPage(authRepository: _auth)),
      ('terms', const LegalDocumentPage(document: LegalDocuments.terms)),
    ]) {
      testWidgets('$name fits $label', (tester) async {
        await _pump(tester, screen, size);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('every sign-up step fits $label', (tester) async {
      await _pump(tester, const SignUpScreen(authRepository: _auth), size);

      Future<void> next(String button) async {
        expect(tester.takeException(), isNull);
        final tracker = tester.getRect(find.byType(SignupProgress));
        expect(tracker.left, greaterThanOrEqualTo(0));
        expect(tracker.right, lessThanOrEqualTo(size.width));
        // A notice from the previous step may still cover the button.
        tester
            .state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger))
            .clearSnackBars();
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text(button));
        await tester.tap(find.text(button));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }

      await tester.enterText(find.byType(TextFormField).at(0), 'Jane');
      await tester.enterText(find.byType(TextFormField).at(1), 'Doe');
      await tester.pump();
      // The heading follows the tracker closely on any screen height.
      expect(
        tester.getTopLeft(find.text('What’s your name?')).dy -
            tester.getRect(find.byType(SignupProgress)).bottom,
        closeTo(28, 1),
      );
      await next('Continue');

      await tester.ensureVisible(find.text('sign up with mobile number'));
      await tester.tap(find.text('sign up with mobile number'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.text('sign up with email'));
      await tester.tap(find.text('sign up with email'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), 'jane@example.com');
      await tester.pump();
      await next('Continue');

      expect(find.text('Verify your email'), findsOneWidget);
      await next('Continue (preview)');

      await tester.enterText(find.byType(TextFormField).at(0), 'Sunny#Day2026');
      await tester.enterText(find.byType(TextFormField).at(1), 'Sunny#Day2026');
      await tester.pump();
      await next('Continue');

      expect(find.text('Create username'), findsOneWidget);
      expect(find.byType(AuthCheckbox), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:insol8_mobile/pages/auth/login_widgets.dart';
import 'package:insol8_mobile/pages/auth/signup/sign_up_screen.dart';
import 'package:insol8_mobile/routes/app_routes.dart';
import 'package:insol8_mobile/services/auth_repository.dart';
import 'package:insol8_mobile/theme/app_theme.dart';
import 'package:insol8_mobile/widgets/auth/auth_motion.dart';
import 'package:insol8_mobile/widgets/auth/handwritten_logo.dart';
import 'package:insol8_mobile/widgets/error_banner.dart';

Widget _app(Widget home, {bool reduceMotion = false}) => MaterialApp(
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
    child: child!,
  ),
  home: home,
);

Widget _steps(int step, {bool reduceMotion = false}) => _app(
  StepTransition(step: step, child: Text('step $step')),
  reduceMotion: reduceMotion,
);

void main() {
  testWidgets('only one step is mounted at a time', (tester) async {
    await tester.pumpWidget(_steps(0));
    await tester.pumpWidget(_steps(1));
    // The old step is still fading out.
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('step 0'), findsOneWidget);
    expect(find.text('step 1'), findsNothing);
    await tester.pumpAndSettle();
    expect(find.text('step 0'), findsNothing);
    expect(find.text('step 1'), findsOneWidget);
  });

  testWidgets('changing back mid-transition ends on the right step', (
    tester,
  ) async {
    await tester.pumpWidget(_steps(0));
    await tester.pumpWidget(_steps(1));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpWidget(_steps(0));
    await tester.pumpAndSettle();
    expect(find.text('step 0'), findsOneWidget);
    final opacity = tester.widget<Opacity>(
      find.ancestor(of: find.text('step 0'), matching: find.byType(Opacity)),
    );
    expect(opacity.opacity, 1);
  });

  testWidgets('steps switch at once when animations are off', (tester) async {
    await tester.pumpWidget(_steps(0, reduceMotion: true));
    await tester.pumpWidget(_steps(1, reduceMotion: true));
    expect(find.text('step 1'), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('the checkbox has a tick only while it is on', (tester) async {
    var value = false;
    await tester.pumpWidget(
      _app(
        Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => AuthCheckbox(
              value: value,
              onChanged: (next) => setState(() => value = next),
            ),
          ),
        ),
      ),
    );
    double tick() => tester
        .widget<AnimatedScale>(
          find.ancestor(
            of: find.byIcon(Icons.check),
            matching: find.byType(AnimatedScale),
          ),
        )
        .scale;
    expect(tick(), 0);
    await tester.tap(find.byType(AuthCheckbox));
    await tester.pumpAndSettle();
    expect(tick(), 1);
  });

  testWidgets('an error stays put while typing instead of blinking', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(402, 1100);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _app(const SignUpScreen(authRepository: UnconfiguredAuthRepository())),
    );
    await tester.pumpAndSettle();
    final first = find.byType(TextFormField).first;
    await tester.enterText(first, 'J');
    await tester.pumpAndSettle();
    expect(find.byType(ErrorBanner), findsOneWidget);
    for (final text in ['Ja', 'Jan', 'Jane']) {
      await tester.enterText(first, text);
      await tester.pump();
      expect(find.byType(ErrorBanner), findsOneWidget, reason: text);
    }
  });

  testWidgets('auth pages animate and come back fully visible', (tester) async {
    final navigator = GlobalKey<NavigatorState>();
    Widget page(String name) => Scaffold(body: Center(child: Text(name)));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        navigatorKey: navigator,
        initialRoute: AppRoutes.getStarted,
        routes: {
          AppRoutes.getStarted: (_) => page('start'),
          AppRoutes.login: (_) => page('login'),
          AppRoutes.settings: (_) => page('settings'),
        },
      ),
    );

    double opacity(String name) => tester
        .widgetList<FadeTransition>(
          find.ancestor(
            of: find.text(name),
            matching: find.byType(FadeTransition),
          ),
        )
        .fold(1, (value, fade) => value * fade.opacity.value);

    navigator.currentState!.pushNamed(AppRoutes.login);
    await tester.pump();
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 20));
      // Never both readable at once.
      expect(opacity('start') * opacity('login'), lessThan(0.1));
    }
    await tester.pumpAndSettle();
    expect(opacity('login'), 1);

    navigator.currentState!.pop();
    await tester.pumpAndSettle();
    expect(opacity('start'), 1);

    // The rest of the app still switches at once.
    navigator.currentState!.pushNamed(AppRoutes.settings);
    await tester.pump();
    expect(
      find.ancestor(
        of: find.text('settings'),
        matching: find.byType(AuthPageTransition),
      ),
      findsNothing,
    );
    expect(opacity('settings'), 1);
  });

  testWidgets('the landing logo plays again on the way back', (tester) async {
    final navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        navigatorKey: navigator,
        initialRoute: AppRoutes.getStarted,
        routes: {
          AppRoutes.getStarted: (_) => const Scaffold(body: HandwrittenLogo()),
          AppRoutes.login: (_) => const Scaffold(body: Text('login')),
        },
      ),
    );
    await tester.pump();
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('inSOL8'), findsOneWidget);

    navigator.currentState!.pushNamed(AppRoutes.login);
    await tester.pumpAndSettle();
    navigator.currentState!.pop();
    await tester.pump();
    // Longer than the page change, so only the logo can still be moving.
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('login'), findsNothing);
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpAndSettle();
  });

  testWidgets('the landing logo is still when animations are off', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const HandwrittenLogo(), reduceMotion: true));
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
  });
}

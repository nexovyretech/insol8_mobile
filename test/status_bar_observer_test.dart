import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:insol8_mobile/routes/app_routes.dart';
import 'package:insol8_mobile/routes/status_bar_observer.dart';

void main() {
  late List<MethodCall> calls;

  setUp(() {
    calls = [];
    final messenger =
        TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      calls.add(call);
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
  });

  /// The bars asked for since the last look, or null if nothing changed.
  Object? bars() {
    final changes = calls.where(
      (call) => call.method == 'SystemChrome.setEnabledSystemUIOverlays',
    );
    final last = changes.isEmpty ? null : changes.last.arguments;
    calls.clear();
    return last;
  }

  const hidden = ['SystemUiOverlay.bottom'];
  const shown = ['SystemUiOverlay.top', 'SystemUiOverlay.bottom'];

  Future<NavigatorState> open(WidgetTester tester) async {
    Widget page(BuildContext _) => const Scaffold();
    await tester.pumpWidget(
      MaterialApp(
        navigatorObservers: [StatusBarObserver()],
        initialRoute: AppRoutes.getStarted,
        routes: {
          AppRoutes.getStarted: page,
          AppRoutes.login: page,
          AppRoutes.home: page,
        },
      ),
    );
    return tester.state<NavigatorState>(find.byType(Navigator));
  }

  testWidgets('the status bar hides on auth pages and returns after them', (
    tester,
  ) async {
    final navigator = await open(tester);
    expect(bars(), hidden);

    navigator.pushNamed(AppRoutes.login);
    await tester.pumpAndSettle();
    expect(bars(), isNull);

    showDialog<void>(
      context: navigator.context,
      builder: (_) => const AlertDialog(),
    );
    await tester.pumpAndSettle();
    expect(bars(), isNull);

    navigator.pushNamedAndRemoveUntil(AppRoutes.home, (_) => false);
    await tester.pumpAndSettle();
    expect(bars(), shown);

    navigator.pushNamedAndRemoveUntil(AppRoutes.getStarted, (_) => false);
    await tester.pumpAndSettle();
    expect(bars(), hidden);
  });

  testWidgets('a status bar swiped back in hides again', (tester) async {
    await open(tester);
    calls.clear();
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      SystemChannels.platform.name,
      SystemChannels.platform.codec.encodeMethodCall(
        const MethodCall('SystemChrome.systemUIChange', [true]),
      ),
      (_) {},
    );
    await tester.pump(const Duration(seconds: 3));
    expect(
      calls.map((call) => call.method),
      contains('SystemChrome.restoreSystemUIOverlays'),
    );
  });
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:insol8_mobile/routes/app_routes.dart';

/// Hides the phone's status bar on the sign-in and onboarding pages and brings
/// it back everywhere else.
class StatusBarObserver extends NavigatorObserver {
  bool _hidden = false;
  Timer? _hideAgain;

  @override
  void didChangeTop(Route<dynamic> topRoute, Route<dynamic>? previousTopRoute) {
    // Dialogs and sheets keep whatever the page under them uses.
    if (topRoute is! PageRoute) return;
    final hide = AppRoutes.animated.contains(topRoute.settings.name);
    if (hide == _hidden) return;
    _hidden = hide;
    _hideAgain?.cancel();
    if (hide) {
      // For when it is swiped back in: no grey band behind it.
      SystemChrome.setSystemUIOverlayStyle(
        const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
        ),
      );
      unawaited(SystemChrome.setSystemUIChangeCallback(_onVisibleChanged));
    }
    unawaited(
      SystemChrome.setEnabledSystemUIMode(
        SystemUiMode.manual,
        overlays: [if (!hide) SystemUiOverlay.top, SystemUiOverlay.bottom],
      ),
    );
  }

  /// Android leaves the bar showing after a swipe, so hide it again.
  Future<void> _onVisibleChanged(bool visible) async {
    _hideAgain?.cancel();
    if (!visible || !_hidden) return;
    _hideAgain = Timer(const Duration(seconds: 2), () {
      if (_hidden) unawaited(SystemChrome.restoreSystemUIOverlays());
    });
  }
}

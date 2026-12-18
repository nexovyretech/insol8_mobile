import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:insol8_mobile/theme/app_colors.dart';

/// Shared timing for the auth screens' animations.
abstract final class AuthMotion {
  static const stepOut = Duration(milliseconds: 110);
  static const stepIn = Duration(milliseconds: 280);
  static const quick = Duration(milliseconds: 180);
  static const entrance = Duration(milliseconds: 900);

  /// [duration], or zero when the phone is set to remove animations.
  static Duration of(BuildContext context, Duration duration) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
}

/// The auth page change: the old page fades out and drifts left, then the new
/// one fades in with a short slide. They never overlap, so text stays clean.
class AuthPageTransition extends StatelessWidget {
  const AuthPageTransition({
    super.key,
    required this.animation,
    required this.secondaryAnimation,
    required this.child,
  });

  final Animation<double> animation;
  final Animation<double> secondaryAnimation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final enter = animation.drive(
      CurveTween(curve: const Interval(0.3, 1, curve: Curves.easeOutCubic)),
    );
    final leave = secondaryAnimation.drive(
      CurveTween(curve: const Interval(0, 0.35, curve: Curves.easeIn)),
    );
    return AnimatedBuilder(
      animation: animation,
      // Behind a page that is fading out; a page still arriving must let the
      // old one show through.
      builder: (context, child) => ColoredBox(
        color: animation.isCompleted
            ? AppColors.background
            : AppColors.background.withValues(alpha: 0),
        child: child,
      ),
      child: FadeTransition(
        opacity: leave.drive(Tween(begin: 1, end: 0)),
        child: SlideTransition(
          position: leave.drive(
            Tween(begin: Offset.zero, end: const Offset(-0.04, 0)),
          ),
          child: FadeTransition(
            opacity: enter,
            child: SlideTransition(
              position: enter.drive(
                Tween(begin: const Offset(0.08, 0), end: Offset.zero),
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Moves between the steps of a flow on one page: the old step fades out,
/// then the new one fades in, sliding from the right going forward and from
/// the left going back.
///
/// Only one step is ever mounted, so fields and focus nodes are never shared
/// by two steps at once. A new [variant] of the same [step] (such as email
/// instead of mobile) fades without sliding.
class StepTransition extends StatefulWidget {
  const StepTransition({
    super.key,
    required this.step,
    this.variant,
    required this.child,
  });

  final int step;
  final Object? variant;
  final Widget child;

  @override
  State<StepTransition> createState() => _StepTransitionState();
}

class _StepTransitionState extends State<StepTransition>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    value: 1,
    duration: AuthMotion.stepIn,
    reverseDuration: AuthMotion.stepOut,
  )..addStatusListener(_onStatus);
  late final _curve = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  );

  /// What is on screen; stays on the old step until it has faded out.
  late StepTransition _shown = widget;
  double _direction = 0;

  bool get _leaving =>
      _shown.step != widget.step || _shown.variant != widget.variant;

  @override
  void didUpdateWidget(StepTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_leaving) {
      _shown = widget;
      // Came back before the old step had finished leaving.
      if (_controller.status == AnimationStatus.reverse) _controller.forward();
    } else if (MediaQuery.disableAnimationsOf(context)) {
      _shown = widget;
      _controller.value = 1;
    } else if (_controller.isDismissed) {
      _swap();
    } else {
      _controller.reverse();
    }
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.dismissed && _leaving) setState(_swap);
  }

  void _swap() {
    _direction = (widget.step - _shown.step).sign.toDouble();
    _shown = widget;
    _controller.forward();
  }

  @override
  void dispose() {
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: _leaving,
      child: AnimatedBuilder(
        animation: _curve,
        builder: (context, child) => Opacity(
          opacity: _curve.value,
          child: Transform.translate(
            // The old step only fades; the new one also slides.
            offset: Offset(
              _leaving ? 0 : _direction * 28 * (1 - _curve.value),
              0,
            ),
            child: child,
          ),
        ),
        child: KeyedSubtree(
          key: ValueKey((_shown.step, _shown.variant)),
          child: _shown.child,
        ),
      ),
    );
  }
}

/// Fades and lifts [child] into place once, when the page first opens.
/// [order] staggers several of them.
class EntranceFade extends StatelessWidget {
  const EntranceFade({
    super.key,
    this.order = 0,
    this.fromScale = 1,
    required this.child,
  });

  final int order;
  final double fromScale;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final start = math.min(order * 0.12, 0.5);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AuthMotion.of(context, AuthMotion.entrance),
      curve: Interval(start, start + 0.5, curve: Curves.easeOutCubic),
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, 18 * (1 - t)),
          child: Transform.scale(
            scale: fromScale + (1 - fromScale) * t,
            child: child,
          ),
        ),
      ),
      child: child,
    );
  }
}

/// Shrinks [child] slightly while a finger is on it.
class PressScale extends StatefulWidget {
  const PressScale({super.key, this.enabled = true, required this.child});

  final bool enabled;
  final Widget child;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _pressed = false;

  void _set(bool pressed) {
    if (_pressed != pressed) setState(() => _pressed = pressed);
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (_) => _set(true),
    onPointerUp: (_) => _set(false),
    onPointerCancel: (_) => _set(false),
    child: AnimatedScale(
      scale: _pressed && widget.enabled ? 0.97 : 1,
      duration: AuthMotion.of(context, const Duration(milliseconds: 120)),
      curve: Curves.easeOut,
      child: widget.child,
    ),
  );
}

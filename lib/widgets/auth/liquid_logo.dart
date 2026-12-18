import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:path_parsing/path_parsing.dart';

/// The full inSOL8 logo, poured in letter by letter: each one swells from a
/// drop and melts into shape, ending with the sun-rayed 8.
///
/// Plays whenever its page comes into view, including on the way back from
/// another page.
class LiquidLogo extends StatefulWidget {
  const LiquidLogo({super.key, this.width = 193});

  final double width;

  @override
  State<LiquidLogo> createState() => _LiquidLogoState();
}

class _LiquidLogoState extends State<LiquidLogo>
    with SingleTickerProviderStateMixin {
  static const _asset = 'assets/logo/getstarted_logo.svg';

  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2000),
  );

  /// Runs while another page covers this one.
  Animation<double>? _covered;
  List<Path>? _letters;
  bool _loading = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final covered = ModalRoute.of(context)?.secondaryAnimation;
    if (covered != _covered) {
      _covered?.removeStatusListener(_onCovered);
      _covered = covered?..addStatusListener(_onCovered);
    }
    if (MediaQuery.disableAnimationsOf(context)) _controller.value = 1;
    if (!_loading) {
      _loading = true;
      unawaited(_load());
    }
  }

  Future<void> _load() async {
    final data = await DefaultAssetBundle.of(context).load(_asset);
    if (!mounted) return;
    final svg = utf8.decode(Uint8List.sublistView(data));
    setState(() {
      _letters = [
        for (final match in RegExp(r'\sd="([^"]+)"').allMatches(svg))
          _parse(match[1]!),
      ];
    });
    _play();
  }

  static Path _parse(String data) {
    final path = Path();
    writeSvgPathDataToPath(data, _PathBuilder(path));
    return path;
  }

  void _play() {
    if (_letters == null || MediaQuery.disableAnimationsOf(context)) return;
    _controller.forward(from: 0);
  }

  void _onCovered(AnimationStatus status) {
    if (MediaQuery.disableAnimationsOf(context)) return;
    // Empty while this page fades back in, so the finished logo never flashes.
    if (status == AnimationStatus.reverse) _controller.value = 0;
    if (status == AnimationStatus.dismissed) _play();
  }

  @override
  void dispose() {
    _covered?.removeStatusListener(_onCovered);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final letters = _letters;
    return Semantics(
      image: true,
      label: 'inSOL8',
      child: RepaintBoundary(
        child: CustomPaint(
          size: _LiquidLogoPainter.artboard * (widget.width / 193),
          painter: letters == null
              ? null
              : _LiquidLogoPainter(letters, _controller),
        ),
      ),
    );
  }
}

class _PathBuilder extends PathProxy {
  _PathBuilder(this.path);

  final Path path;

  @override
  void moveTo(double x, double y) => path.moveTo(x, y);

  @override
  void lineTo(double x, double y) => path.lineTo(x, y);

  @override
  void cubicTo(
    double x1,
    double y1,
    double x2,
    double y2,
    double x3,
    double y3,
  ) => path.cubicTo(x1, y1, x2, y2, x3, y3);

  @override
  void close() => path.close();
}

class _LiquidLogoPainter extends CustomPainter {
  _LiquidLogoPainter(this.letters, this.progress) : super(repaint: progress);

  /// The size the logo's paths are drawn at.
  static const artboard = Size(193, 176);
  static const _color = Color(0xFFFF3C00);

  final List<Path> letters;
  final Animation<double> progress;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / artboard.width);
    for (var i = 0; i < letters.length; i++) {
      // The 8 is much bigger than the letters, so it takes longer.
      final isLast = i == letters.length - 1;
      final start = i * 0.09;
      final length = isLast ? 1 - start : 0.45;
      final t = ((progress.value - start) / length).clamp(0.0, 1.0);
      if (t > 0) _paintLetter(canvas, letters[i], t, isLast ? 2 : 1);
    }
  }

  void _paintLetter(Canvas canvas, Path letter, double t, double weight) {
    final fill = Paint()..color = _color;
    if (t == 1) {
      canvas.drawPath(letter, fill);
      return;
    }
    final bounds = letter.getBounds();
    final grown = Curves.easeOutCubic.transform(t);
    // How liquid it still is: 1 is a drop, 0 is the finished letter.
    final liquid = 1 - Curves.easeInOutCubic.transform(t);
    final scale = 0.1 + 0.9 * grown;
    final wobble = 0.14 * math.sin(t * math.pi * 3) * (1 - t);

    // Blurring and then sharpening the edge rounds corners and fuses gaps the
    // way surface tension does. Both ease off to nothing as it settles.
    final contrast = 1.0 + 17.0 * math.min<double>(1, liquid * 4);
    final tension = ui.ImageFilter.compose(
      outer: ColorFilter.matrix([
        ...[0, 0, 0, 0, _color.r * 255],
        ...[0, 0, 0, 0, _color.g * 255],
        ...[0, 0, 0, 0, _color.b * 255],
        ...[0, 0, 0, contrast, -(contrast - 1) / 2 * 255],
      ]),
      inner: ui.ImageFilter.blur(
        sigmaX: 3.5 * weight * liquid,
        sigmaY: 3.5 * weight * liquid,
        tileMode: TileMode.decal,
      ),
    );
    canvas
      ..saveLayer(bounds.inflate(24 * weight), Paint()..imageFilter = tension)
      ..translate(
        bounds.center.dx,
        bounds.center.dy + 16 * weight * (1 - grown),
      )
      ..scale(scale * (1 + wobble), scale * (1 - wobble))
      ..translate(-bounds.center.dx, -bounds.center.dy)
      ..drawPath(letter, fill)
      ..drawPath(
        letter,
        Paint()
          ..color = _color
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = 14 * weight * liquid,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_LiquidLogoPainter oldDelegate) =>
      oldDelegate.letters != letters || oldDelegate.progress != progress;
}

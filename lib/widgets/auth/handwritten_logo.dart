import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:path_parsing/path_parsing.dart';

/// The full inSOL8 logo, written out stroke by stroke like handwriting: the
/// letters in reading order, then the 8 in one sweep and its sun rays.
///
/// Plays whenever its page comes into view, including on the way back from
/// another page.
class HandwrittenLogo extends StatefulWidget {
  const HandwrittenLogo({super.key, this.width = 193});

  final double width;

  @override
  State<HandwrittenLogo> createState() => _HandwrittenLogoState();
}

class _HandwrittenLogoState extends State<HandwrittenLogo>
    with SingleTickerProviderStateMixin {
  static const _asset = 'assets/logo/getstarted_logo.svg';

  late final _controller = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: _writing.last.last.end),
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
          size: _HandwrittenLogoPainter.artboard * (widget.width / 193),
          painter: letters == null
              ? null
              : _HandwrittenLogoPainter(letters, _controller),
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

/// One movement of the pen, along the middle of part of a letter.
class _PenStroke {
  _PenStroke(String path, this.width, this.start, int duration)
    : end = start + duration,
      line = _HandwrittenLogoState._parse(path).computeMetrics().single;

  final ui.PathMetric line;

  /// A little wider than the letter's own line, which trims it.
  final double width;

  /// Milliseconds from the start of the writing.
  final int start;
  final int end;
}

/// The pen strokes of each letter, in the order the logo file lists them.
/// They trace that artwork, so they must change if the logo's shapes do.
final _writing = [
  // I
  [_PenStroke('M35.6 22V61', 12, 0, 240)],
  // N
  [_PenStroke('M50.4 61V26L56 25L70 57.5L76 57V21', 11.5, 270, 520)],
  // S
  [
    _PenStroke(
      'M22 71.5C21.5 67 18.5 65 13.3 65C8 65 5 67.8 5 71.8C5 76 8.5 78.3 13.6 '
      '78.7C20 79.3 23.7 81.5 23.7 85.7C23.7 90.3 19.5 92.8 14 92.8C8 92.8 '
      '4 90 4 86',
      9.8,
      820,
      500,
    ),
  ],
  // O
  [
    _PenStroke(
      'M48.3 65.4A13.5 13.5 0 0 0 48.3 92.4A13.5 13.5 0 0 0 48.3 65.4',
      12,
      1350,
      440,
    ),
  ],
  // L
  [_PenStroke('M75.3 60V91.7H95', 12.5, 1820, 320)],
  // 8, then its rays from top to bottom
  [
    _PenStroke(
      'M134 18.1A35.2 35.2 0 0 0 140.1 88'
      'A35.2 35.2 0 1 1 104.9 123.2',
      40,
      2160,
      950,
    ),
    _PenStroke('M148 41L172 4', 28, 3050, 200),
    _PenStroke('M153 47.5L192 30.5', 28, 3150, 200),
    _PenStroke('M154 56L193 63.5', 34, 3250, 200),
  ],
];

class _HandwrittenLogoPainter extends CustomPainter {
  _HandwrittenLogoPainter(this.letters, this.progress)
    : super(repaint: progress);

  /// The size the logo's paths are drawn at.
  static const artboard = Size(193, 176);
  static const _color = Color(0xFFFF3C00);

  final List<Path> letters;
  final Animation<double> progress;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / artboard.width);
    final now = progress.value * _writing.last.last.end;
    for (var i = 0; i < letters.length; i++) {
      final strokes = _writing[i];
      if (now >= strokes.last.end) {
        canvas.drawPath(letters[i], Paint()..color = _color);
      } else if (now > strokes.first.start) {
        _paintWriting(canvas, letters[i], strokes, now);
      }
    }
  }

  /// Draws [letter] only where the pen has been, so its edges are always the
  /// real logo's.
  void _paintWriting(
    Canvas canvas,
    Path letter,
    List<_PenStroke> strokes,
    double now,
  ) {
    final bounds = letter.getBounds().inflate(1);
    canvas
      ..save()
      ..clipRect(bounds)
      ..saveLayer(bounds, Paint())
      ..drawPath(letter, Paint()..color = _color)
      ..saveLayer(bounds, Paint()..blendMode = BlendMode.dstIn);
    for (final stroke in strokes) {
      final t = (now - stroke.start) / (stroke.end - stroke.start);
      if (t > 0) _paintStroke(canvas, stroke, math.min(t, 1));
    }
    canvas
      ..restore()
      ..restore()
      ..restore();
  }

  /// The stroke so far, tapering to a thin brush tip where the pen is.
  void _paintStroke(Canvas canvas, _PenStroke stroke, double t) {
    const slices = 14;
    final taper = stroke.width * 1.3;
    final pen =
        Curves.easeInOutSine.transform(t) * (stroke.line.length + taper);
    final brush = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (var i = 0; i <= slices; i++) {
      final behind = i / slices;
      final reached = pen - taper * behind;
      if (reached <= 0) break;
      canvas.drawPath(
        stroke.line.extractPath(0, math.min(reached, stroke.line.length)),
        brush..strokeWidth = stroke.width * (0.2 + 0.8 * math.sqrt(behind)),
      );
    }
  }

  @override
  bool shouldRepaint(_HandwrittenLogoPainter oldDelegate) =>
      oldDelegate.letters != letters || oldDelegate.progress != progress;
}

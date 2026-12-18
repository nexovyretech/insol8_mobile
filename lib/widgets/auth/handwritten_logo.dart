import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:path_parsing/path_parsing.dart';

/// The full inSOL8 logo, written in liquid ink: the letters in reading order,
/// then the 8 in one sweep with its sun rays bubbling out. Each letter melts
/// into its final shape with a small bounce.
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
    duration: Duration(milliseconds: _writing.last.settled),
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
              : _HandwrittenLogoPainter(
                  letters,
                  _controller,
                  MediaQuery.devicePixelRatioOf(context),
                ),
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

/// Ink that appears between [start] and [end], in milliseconds.
sealed class _Ink {
  const _Ink(this.start, int duration) : end = start + duration;

  final int start;
  final int end;

  void paint(Canvas canvas, double t);
}

/// A rounded line that flows along [line] behind a bead of ink.
class _PenStroke extends _Ink {
  _PenStroke(String path, this.width, super.start, super.duration)
    : line = _HandwrittenLogoState._parse(path).computeMetrics().single;

  final ui.PathMetric line;
  final double width;

  @override
  void paint(Canvas canvas, double t) {
    final reached = line.length * Curves.easeInOutSine.transform(t);
    // The first drop swells before it starts to run.
    final wide = width * Curves.easeOut.transform(math.min(1, t * 4));
    canvas.drawPath(
      line.extractPath(0, reached),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = wide,
    );
    final bead = math.min(2.2, width * 0.25) * math.sin(math.pi * t);
    canvas.drawCircle(
      line.getTangentForOffset(reached)!.position,
      wide / 2 + bead,
      Paint(),
    );
  }
}

/// A sun ray that springs out from [root], on the ring of the 8.
class _Ray extends _Ink {
  _Ray(String path, this.root, super.start, super.duration)
    : shape = _HandwrittenLogoState._parse(path);

  final Path shape;
  final Offset root;

  @override
  void paint(Canvas canvas, double t) {
    final scale = const Cubic(0.34, 1.8, 0.64, 1).transform(t);
    canvas
      ..save()
      ..translate(root.dx, root.dy)
      ..scale(scale)
      ..translate(-root.dx, -root.dy)
      ..drawPath(shape, Paint())
      // Plumper than the final ray, so its tip stays round while wet.
      ..drawPath(
        shape,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = 2.5,
      )
      ..restore();
  }
}

class _Letter {
  _Letter(this.wetness, this.ink)
    : start = ink.first.start,
      written = ink.last.end - 50;

  /// How far the wet ink's edges run together.
  final double wetness;
  final List<_Ink> ink;
  final int start;

  /// When it starts turning from ink into the final shape.
  final int written;

  int get settled => written + 340;
}

/// How each letter is written, in the order the logo file lists them. This
/// traces that artwork, so it must change if the logo's shapes do.
final _writing = [
  // I
  _Letter(1.6, [_PenStroke('M35.6 29V53.5', 8.4, 0, 240)]),
  // N
  _Letter(1.4, [
    _PenStroke('M50.4 53.8V28.8H57L69.3 53.8H75.9V28.8', 7.8, 110, 400),
  ]),
  // S
  _Letter(1.4, [
    _PenStroke(
      'M21.9 70C21 67 18 65 13.3 65C8 65 5 67.8 5 71.8C5 76 8.5 78.3 13.6 '
      '78.7C20 79.3 23.7 81.5 23.7 85.7C23.7 90.3 19.5 92.8 14 92.8C8.5 92.8 '
      '4.8 91 4.2 87',
      7.4,
      270,
      400,
    ),
  ]),
  // O
  _Letter(1.6, [
    _PenStroke(
      'M48.3 65.4A13.5 13.5 0 0 0 48.3 92.4A13.5 13.5 0 0 0 48.3 65.4',
      8,
      440,
      360,
    ),
  ]),
  // L
  _Letter(1.6, [_PenStroke('M75.3 66.7V91.5H88.2', 7.8, 600, 280)]),
  // 8: the long sweep, the thin side of its top ring, then the rays.
  _Letter(2.6, [
    _PenStroke(
      'M128.1 19.7A35.2 35.2 0 0 0 140.1 88'
      'A35.2 35.2 0 1 1 104.9 123.2',
      35.2,
      700,
      640,
    ),
    _PenStroke('M140.1 30.8A22 22 0 0 1 151.1 71.9', 8.8, 860, 300),
    _Ray(
      'M150.6 23.5L165.9 9.5C167.9 7.6 171 9.9 169.8 12.4L160.9 30.5L156 41'
      'L148 33Z',
      const Offset(152.1, 34.3),
      960,
      300,
    ),
    _Ray(
      'M163.4 34L183.9 31.4C186.7 31.1 187.8 34.8 185.4 36L167.4 45.5L160.5 52'
      'L157.5 42Z',
      const Offset(160.4, 44.2),
      1040,
      300,
    ),
    _Ray(
      'M167.4 49.9L185.4 59.3C187.8 60.6 186.7 64.3 183.9 64L163.4 61.4'
      'L157.5 62.5L160.5 51Z',
      const Offset(161.5, 57.2),
      1120,
      300,
    ),
  ]),
];

class _HandwrittenLogoPainter extends CustomPainter {
  _HandwrittenLogoPainter(this.letters, this.progress, this.pixelRatio)
    : super(repaint: progress);

  /// The size the logo's paths are drawn at.
  static const artboard = Size(193, 176);
  static const _color = Color(0xFFFF3C00);

  final List<Path> letters;
  final Animation<double> progress;
  final double pixelRatio;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / artboard.width;
    canvas.scale(scale);
    final now = progress.value * _writing.last.settled;
    for (var i = 0; i < letters.length; i++) {
      final letter = _writing[i];
      if (now >= letter.settled) {
        canvas.drawPath(letters[i], Paint()..color = _color);
      } else if (now > letter.start) {
        _paintWet(canvas, letters[i], letter, now, scale * pixelRatio);
      }
    }
  }

  /// Blurs the ink and then sharpens its edge again, which rounds corners and
  /// pulls nearby shapes together like surface tension. Fading the ink into
  /// the real [shape] before sharpening makes one melt into the other.
  void _paintWet(
    Canvas canvas,
    Path shape,
    _Letter letter,
    double now,
    double pixels,
  ) {
    final settle = ((now - letter.written) / (letter.settled - letter.written))
        .clamp(0.0, 1.0);
    final melted = Curves.easeInOut.transform(math.min(1, settle / 0.6));
    final blur =
        letter.wetness *
        (1 -
            const Interval(0.35, 1, curve: Curves.easeInOut).transform(settle));
    // Keeps the edge about one pixel soft at any blur.
    final contrast = math.max<double>(1, blur * pixels * 2.5);
    final tension = ui.ImageFilter.compose(
      outer: ColorFilter.matrix([
        ...[0, 0, 0, 0, _color.r * 255],
        ...[0, 0, 0, 0, _color.g * 255],
        ...[0, 0, 0, 0, _color.b * 255],
        ...[0, 0, 0, contrast, -(contrast - 1) / 2 * 255],
      ]),
      inner: ui.ImageFilter.blur(
        sigmaX: blur,
        sigmaY: blur,
        tileMode: TileMode.decal,
      ),
    );

    final box = shape.getBounds();
    final area = box.inflate(16);
    final bounce =
        0.07 * math.sin(settle * math.pi * 2.5) * math.pow(1 - settle, 2);
    canvas
      ..save()
      ..translate(box.center.dx, box.bottom)
      ..scale(1 + bounce, 1 - bounce)
      ..translate(-box.center.dx, -box.bottom)
      ..saveLayer(area, Paint()..imageFilter = tension)
      ..saveLayer(
        area,
        Paint()
          ..color = Color.from(alpha: 1 - melted, red: 0, green: 0, blue: 0),
      );
    for (final ink in letter.ink) {
      final t = (now - ink.start) / (ink.end - ink.start);
      if (t > 0) ink.paint(canvas, math.min(t, 1));
    }
    canvas
      ..restore()
      ..drawPath(
        shape,
        Paint()
          ..color = Color.from(alpha: melted, red: 0, green: 0, blue: 0)
          ..blendMode = BlendMode.plus,
      )
      ..restore()
      ..restore();
  }

  @override
  bool shouldRepaint(_HandwrittenLogoPainter oldDelegate) =>
      oldDelegate.letters != letters ||
      oldDelegate.progress != progress ||
      oldDelegate.pixelRatio != pixelRatio;
}

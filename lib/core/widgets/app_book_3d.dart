import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'app_book_cover.dart';

/// Perspective strength shared by the cover transform and the painted sides,
/// so both project with the same camera.
const double _perspective = 0.0016;

/// A book drawn in 3D: the cover in perspective, with its page block, spine,
/// back board and a soft floor shadow painted to match the same rotation.
class AppBook3D extends StatelessWidget {
  const AppBook3D({
    super.key,
    required this.child,
    required this.width,
    required this.height,
    this.angle = -0.38,
    this.thickness,
    this.lift = 0,
    this.boardColor = const Color(0xFF2B3332),
    this.coverUrl,
  });

  /// When given, the spine and back board take their colour from this
  /// cover image instead of [boardColor].
  final String? coverUrl;

  /// The cover image.
  final Widget child;
  final double width;
  final double height;

  /// Rotation around the vertical axis, in radians. Negative turns the
  /// fore-edge (pages) towards the viewer.
  final double angle;

  /// Depth of the book; defaults to a tenth of its width.
  final double? thickness;

  /// How far the book floats above its shadow, in logical pixels.
  final double lift;

  /// Colour of the spine and back board.
  final Color boardColor;

  @override
  Widget build(BuildContext context) {
    final String url = coverUrl?.trim() ?? '';
    if (url.isEmpty) return _build(context, boardColor);
    return FutureBuilder<Color?>(
      future: CoverTone.of(url),
      initialData: CoverTone.cached(url),
      builder: (BuildContext context, AsyncSnapshot<Color?> snap) =>
          _build(context, snap.data ?? boardColor),
    );
  }

  Widget _build(BuildContext context, Color board) {
    final double depth = thickness ?? width * 0.1;
    // Pages sit on the fore-edge, which is on the right in LTR and on the
    // left in RTL (Arabic books open the other way).
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final double a = rtl ? -angle : angle;
    final Matrix4 transform = Matrix4.identity()
      ..setEntry(3, 2, _perspective)
      ..rotateY(a);

    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          // Floor shadow, wider and softer the higher the book floats.
          Positioned(
            left: width * 0.06,
            right: width * 0.02,
            bottom: -10 - lift * 0.2,
            height: 22,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(40),
                  gradient: RadialGradient(
                    colors: <Color>[
                      Colors.black.withValues(
                        alpha: (0.26 - lift * 0.008).clamp(0.08, 0.26),
                      ),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          Transform.translate(
            offset: Offset(0, -lift),
            child: Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                Positioned.fill(
                  child: CustomPaint(
                    painter: _BookSidesPainter(
                      angle: a,
                      depth: depth,
                      board: board,
                      foreEdgeRight: !rtl,
                    ),
                  ),
                ),
                Transform(
                  alignment: Alignment.center,
                  transform: transform,
                  child: SizedBox(
                    width: width,
                    height: height,
                    child: AppBookCover(
                      radius: 6,
                      elevated: false,
                      child: child,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BookSidesPainter extends CustomPainter {
  _BookSidesPainter({
    required this.angle,
    required this.depth,
    required this.board,
    required this.foreEdgeRight,
  });

  final double angle;
  final double depth;
  final Color board;
  final bool foreEdgeRight;

  /// Projects a point given relative to the cover's centre (z grows away
  /// from the viewer) exactly like the cover's Matrix4 does.
  Offset _p(Size s, double x, double y, double z) {
    final double c = math.cos(angle), n = math.sin(angle);
    final double xr = x * c + z * n;
    final double zr = -x * n + z * c;
    final double w = 1 + _perspective * zr;
    return Offset(s.width / 2 + xr / w, s.height / 2 + y / w);
  }

  Path _quad(List<Offset> o) => Path()
    ..moveTo(o[0].dx, o[0].dy)
    ..lineTo(o[1].dx, o[1].dy)
    ..lineTo(o[2].dx, o[2].dy)
    ..lineTo(o[3].dx, o[3].dy)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    final double hw = size.width / 2, hh = size.height / 2;
    final double fore = foreEdgeRight ? hw : -hw;
    final double spine = -fore;

    // Back board.
    final Path back = _quad(<Offset>[
      _p(size, -hw, -hh, depth),
      _p(size, hw, -hh, depth),
      _p(size, hw, hh, depth),
      _p(size, -hw, hh, depth),
    ]);
    canvas.drawPath(back, Paint()..color = board);

    // Spine.
    canvas.drawPath(
      _quad(<Offset>[
        _p(size, spine, -hh, 0),
        _p(size, spine, -hh, depth),
        _p(size, spine, hh, depth),
        _p(size, spine, hh, 0),
      ]),
      Paint()..color = Color.lerp(board, Colors.black, 0.25)!,
    );

    // Page block, inset a little inside the boards.
    const double inset = 2.5;
    final double px = fore - (foreEdgeRight ? 1.5 : -1.5);
    final Offset f0 = _p(size, px, -hh + inset, 1.2);
    final Offset b0 = _p(size, px, -hh + inset, depth - 1.2);
    final Offset b1 = _p(size, px, hh - inset, depth - 1.2);
    final Offset f1 = _p(size, px, hh - inset, 1.2);
    final Path pages = _quad(<Offset>[f0, b0, b1, f1]);
    canvas.drawPath(
      pages,
      Paint()
        ..shader = LinearGradient(
          colors: const <Color>[Color(0xFFFBF8F1), Color(0xFFE2DBCC)],
        ).createShader(Rect.fromPoints(f0, b1)),
    );
    // Fine lines for the edges of the leaves.
    final Paint leaf = Paint()
      ..color = const Color(0x14000000)
      ..strokeWidth = 0.6;
    for (int i = 1; i < 9; i++) {
      final double t = i / 9;
      canvas.drawLine(Offset.lerp(f0, b0, t)!, Offset.lerp(f1, b1, t)!, leaf);
    }
  }

  @override
  bool shouldRepaint(_BookSidesPainter old) =>
      old.angle != angle || old.depth != depth || old.board != board;
}

/// A 3D book that floats gently and can be turned with a finger; it eases
/// back to rest when let go.
class AppBook3DInteractive extends StatefulWidget {
  const AppBook3DInteractive({
    super.key,
    required this.child,
    required this.width,
    required this.height,
    this.restAngle = -0.42,
    this.coverUrl,
  });

  final String? coverUrl;
  final Widget child;
  final double width;
  final double height;
  final double restAngle;

  @override
  State<AppBook3DInteractive> createState() => _AppBook3DInteractiveState();
}

class _AppBook3DInteractiveState extends State<AppBook3DInteractive>
    with TickerProviderStateMixin {
  late final AnimationController _float = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3600),
  );
  late final AnimationController _settle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..forward();

  double _drag = 0;
  double _settleFrom = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _float.stop();
      _intro.value = 1;
    } else if (!_float.isAnimating) {
      _float.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _float.dispose();
    _settle.dispose();
    _intro.dispose();
    super.dispose();
  }

  void _onUpdate(DragUpdateDetails d) {
    if (_settle.isAnimating) {
      // Pick up from wherever the spring-back had reached.
      _drag = _settleFrom * (1 - _settle.value);
      _settle.stop();
    }
    setState(() {
      final double dir = Directionality.of(context) == TextDirection.rtl
          ? -1
          : 1;
      _drag = (_drag + dir * d.delta.dx / 140).clamp(-1.0, 1.15);
    });
  }

  void _onEnd(DragEndDetails _) {
    _settleFrom = _drag;
    _drag = 0;
    _settle
      ..value = 0
      ..animateTo(1, curve: Curves.elasticOut);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onHorizontalDragUpdate: _onUpdate,
      onHorizontalDragEnd: _onEnd,
      child: AnimatedBuilder(
        animation: Listenable.merge(<Listenable>[_float, _settle, _intro]),
        builder: (BuildContext context, Widget? child) {
          final double f = Curves.easeInOut.transform(_float.value);
          final double intro = Curves.easeOutCubic.transform(_intro.value);
          final double drag = _settle.isAnimating
              ? _settleFrom * (1 - _settle.value)
              : _drag;
          // Turns in from flat on open, then sways a little while idle.
          final double angle =
              widget.restAngle * intro + (f - 0.5) * 0.1 + drag;
          return AppBook3D(
            width: widget.width,
            height: widget.height,
            angle: angle,
            lift: 4 + f * 8,
            coverUrl: widget.coverUrl,
            child: child!,
          );
        },
        child: widget.child,
      ),
    );
  }
}

/// Reads the colour along the binding edge of a cover image, darkened a
/// little, so a 3D book's spine and back match its own cover. Results are
/// cached per URL.
class CoverTone {
  CoverTone._();

  static final Map<String, Color?> _done = <String, Color?>{};
  static final Map<String, Future<Color?>> _pending =
      <String, Future<Color?>>{};

  static Color? cached(String url) => _done[url];

  static Future<Color?> of(String url) {
    if (_done.containsKey(url)) return Future<Color?>.value(_done[url]);
    return _pending[url] ??= _read(url).then((Color? c) {
      _done[url] = c;
      _pending.remove(url);
      return c;
    });
  }

  static Future<Color?> _read(String url) async {
    try {
      final ui.Image image = await _load(NetworkImage(url));
      final ByteData? data = await image.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      );
      if (data == null) return null;
      final int w = image.width, h = image.height;
      // Sample a band near the left edge (the binding on printed covers),
      // skipping the very edge and any thin frame lines.
      int r = 0, g = 0, b = 0, n = 0;
      for (int y = (h * 0.1).round(); y < h * 0.9; y += math.max(1, h ~/ 60)) {
        for (
          int x = (w * 0.04).round();
          x < w * 0.12;
          x += math.max(1, w ~/ 80)
        ) {
          final int i = (y * w + x) * 4;
          r += data.getUint8(i);
          g += data.getUint8(i + 1);
          b += data.getUint8(i + 2);
          n++;
        }
      }
      if (n == 0) return null;
      final Color avg = Color.fromARGB(255, r ~/ n, g ~/ n, b ~/ n);
      final HSLColor hsl = HSLColor.fromColor(avg);
      return hsl
          .withLightness((hsl.lightness * 0.72).clamp(0.08, 0.6))
          .toColor();
    } catch (_) {
      return null;
    }
  }

  static Future<ui.Image> _load(ImageProvider provider) {
    final Completer<ui.Image> done = Completer<ui.Image>();
    final ImageStream stream = provider.resolve(ImageConfiguration.empty);
    late final ImageStreamListener listener;
    listener = ImageStreamListener(
      (ImageInfo info, bool _) {
        if (!done.isCompleted) done.complete(info.image);
        stream.removeListener(listener);
      },
      onError: (Object e, StackTrace? st) {
        if (!done.isCompleted) done.completeError(e, st);
        stream.removeListener(listener);
      },
    );
    stream.addListener(listener);
    return done.future;
  }
}

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/jarvis_theme.dart';

// ───────────────────────── Background ─────────────────────────

/// Deep-space backdrop: gradient, holo grid, scanlines and a sweeping beam.
class HoloBackground extends StatefulWidget {
  const HoloBackground({super.key, required this.child});

  final Widget child;

  @override
  State<HoloBackground> createState() => _HoloBackgroundState();
}

class _HoloBackgroundState extends State<HoloBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sweep = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 7),
  )..repeat();

  @override
  void dispose() {
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const RepaintBoundary(child: CustomPaint(painter: _GridPainter())),
        RepaintBoundary(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _sweep,
              builder: (context, _) =>
                  CustomPaint(painter: _SweepPainter(_sweep.value)),
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}

class _GridPainter extends CustomPainter {
  const _GridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [J.bg0, J.bg1, J.bg2],
          stops: [0, .55, 1],
        ).createShader(rect),
    );

    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset(size.width / 2, size.height * 1.02),
          size.width * 1.1,
          [const Color(0x4038BDF8), const Color(0x0038BDF8)],
        ),
    );
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset(size.width / 2, size.height * .22),
          size.width * .8,
          [const Color(0x2238BDF8), const Color(0x0038BDF8)],
        ),
    );

    const step = 34.0;
    final center = Offset(size.width / 2, size.height * .4);
    final maxDist = size.longestSide * .62;
    final grid = Paint()..strokeWidth = 1;
    for (double x = 0; x <= size.width; x += step) {
      final a = (1 - ((x - center.dx).abs() / maxDist)).clamp(0.0, 1.0);
      grid.color = J.arcHot.withValues(alpha: .05 * a);
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (double y = 0; y <= size.height; y += step) {
      final a = (1 - ((y - center.dy).abs() / maxDist)).clamp(0.0, 1.0);
      grid.color = J.arcHot.withValues(alpha: .05 * a);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    final scan = Paint()..color = const Color(0x087DD3FC);
    for (double y = 0; y < size.height; y += 4) {
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, 1.4), scan);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SweepPainter extends CustomPainter {
  _SweepPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final y = -40 + (size.height + 80) * t;
    final band = Rect.fromLTWH(0, y - 60, size.width, 60);
    canvas.drawRect(
      band,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x0038BDF8), Color(0x1438BDF8)],
        ).createShader(band),
    );
    final lineRect = Rect.fromLTWH(0, y, size.width, 1.5);
    canvas.drawRect(
      lineRect,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0x0038BDF8), Color(0x997DD3FC), Color(0x0038BDF8)],
        ).createShader(lineRect),
    );
  }

  @override
  bool shouldRepaint(_SweepPainter old) => old.t != t;
}

// ───────────────────────── Panels & titles ─────────────────────────

/// Glass panel with glowing border and HUD corner brackets.
class HoloPanel extends StatelessWidget {
  const HoloPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.accent = J.arcHot,
    this.highlight = false,
    this.margin,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color accent;
  final bool highlight;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accent.withValues(alpha: highlight ? .14 : .07),
            const Color(0xC0030C1A),
          ],
        ),
        border: Border.all(
          color: accent.withValues(alpha: highlight ? .6 : .25),
        ),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: highlight ? .22 : .08),
            blurRadius: highlight ? 26 : 18,
          ),
        ],
      ),
      child: CustomPaint(
        foregroundPainter: _CornerPainter(accent),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class _CornerPainter extends CustomPainter {
  _CornerPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const l = 12.0;
    const inset = 5.0;
    final p = Paint()
      ..color = color.withValues(alpha: .85)
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.square;
    final w = size.width, h = size.height;
    final path = Path()
      ..moveTo(inset, inset + l)
      ..lineTo(inset, inset)
      ..lineTo(inset + l, inset)
      ..moveTo(w - inset - l, inset)
      ..lineTo(w - inset, inset)
      ..lineTo(w - inset, inset + l)
      ..moveTo(w - inset, h - inset - l)
      ..lineTo(w - inset, h - inset)
      ..lineTo(w - inset - l, h - inset)
      ..moveTo(inset + l, h - inset)
      ..lineTo(inset, h - inset)
      ..lineTo(inset, h - inset - l);
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(_CornerPainter old) => old.color != color;
}

/// `◆ // TITLE ─────────` section header.
class HoloSectionTitle extends StatelessWidget {
  const HoloSectionTitle(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 10),
      child: Row(
        children: [
          Transform.rotate(
            angle: math.pi / 4,
            child: Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: J.arcHot,
                boxShadow: const [BoxShadow(color: J.arc, blurRadius: 8)],
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '// ${text.toUpperCase()}',
            style: JText.mono(size: 11.5, color: J.arcHot, spacing: 2.4,
                weight: FontWeight.w600),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              height: 1,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0x807DD3FC), Color(0x007DD3FC)],
                ),
              ),
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 6), trailing!],
        ],
      ),
    );
  }
}

/// Small mono status line, e.g. errors or hints.
class HoloNotice extends StatelessWidget {
  const HoloNotice(this.text, {super.key, this.color = J.danger, this.icon});

  final String text;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: color.withValues(alpha: .08),
        border: Border(
          left: BorderSide(color: color, width: 3),
          top: BorderSide(color: color.withValues(alpha: .3)),
          right: BorderSide(color: color.withValues(alpha: .3)),
          bottom: BorderSide(color: color.withValues(alpha: .3)),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon ?? Icons.warning_amber_rounded, size: 16, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: JText.mono(size: 12, color: color)),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────── Loader ─────────────────────────

class HoloLoader extends StatefulWidget {
  const HoloLoader({super.key, this.label = 'СИНХРОНИЗАЦИЯ', this.size = 64});

  final String label;
  final double size;

  @override
  State<HoloLoader> createState() => _HoloLoaderState();
}

class _HoloLoaderState extends State<HoloLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: widget.size,
              child: AnimatedBuilder(
                animation: _c,
                builder: (context, _) =>
                    CustomPaint(painter: _LoaderPainter(_c.value)),
              ),
            ),
            const SizedBox(height: 14),
            BlinkingText(
              '${widget.label}…',
              style: JText.mono(size: 11, color: J.arcHot, spacing: 2.4),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoaderPainter extends CustomPainter {
  _LoaderPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    p
      ..color = J.lineSoft
      ..strokeWidth = 1;
    canvas.drawCircle(c, r - 1, p);
    final a = t * math.pi * 2;
    p
      ..color = J.arcHot
      ..strokeWidth = 3
      ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 3);
    canvas.drawArc(Rect.fromCircle(center: c, radius: r - 2), a, 1.6, false, p);
    canvas.drawArc(
        Rect.fromCircle(center: c, radius: r - 2), a + math.pi, 1.6, false, p);
    p
      ..color = J.arc.withValues(alpha: .7)
      ..strokeWidth = 2;
    canvas.drawArc(
        Rect.fromCircle(center: c, radius: r * .62), -a * 1.4, 2.2, false, p);
    canvas.drawCircle(
      c,
      r * .22 * (0.9 + .1 * math.sin(a * 2)),
      Paint()
        ..color = J.arcHot
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
  }

  @override
  bool shouldRepaint(_LoaderPainter old) => old.t != t;
}

// ───────────────────────── Text effects ─────────────────────────

class BlinkingText extends StatefulWidget {
  const BlinkingText(this.text, {super.key, required this.style});

  final String text;
  final TextStyle style;

  @override
  State<BlinkingText> createState() => _BlinkingTextState();
}

class _BlinkingTextState extends State<BlinkingText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween(begin: .35, end: 1.0).animate(_c),
      child: Text(widget.text, style: widget.style),
    );
  }
}

/// Types text character by character with a blinking block cursor.
class TypewriterText extends StatefulWidget {
  const TypewriterText(
    this.text, {
    super.key,
    required this.style,
    this.delay = Duration.zero,
    this.charDuration = const Duration(milliseconds: 32),
    this.keepCursor = true,
    this.textAlign,
  });

  final String text;
  final TextStyle style;
  final Duration delay;
  final Duration charDuration;
  final bool keepCursor;
  final TextAlign? textAlign;

  @override
  State<TypewriterText> createState() => _TypewriterTextState();
}

class _TypewriterTextState extends State<TypewriterText> {
  int _count = 0;
  bool _cursorOn = true;
  bool _started = false;
  Timer? _typer;
  Timer? _cursor;
  Timer? _startTimer;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void didUpdateWidget(TypewriterText old) {
    super.didUpdateWidget(old);
    if (old.text != widget.text) {
      _typer?.cancel();
      _startTimer?.cancel();
      _count = 0;
      _start();
    }
  }

  void _start() {
    _cursor ??= Timer.periodic(const Duration(milliseconds: 520), (_) {
      if (mounted) setState(() => _cursorOn = !_cursorOn);
    });
    _startTimer = Timer(widget.delay, () {
      if (!mounted) return;
      setState(() => _started = true);
      _typer = Timer.periodic(widget.charDuration, (t) {
        if (!mounted) return t.cancel();
        if (_count >= widget.text.length) {
          t.cancel();
          if (!widget.keepCursor) {
            _cursor?.cancel();
            setState(() => _cursorOn = false);
          }
          return;
        }
        setState(() => _count++);
      });
    });
  }

  @override
  void dispose() {
    _typer?.cancel();
    _cursor?.cancel();
    _startTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final done = _count >= widget.text.length;
    final showCursor =
        _started && _cursorOn && (widget.keepCursor || !done);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: widget.text.substring(0, _count)),
          TextSpan(
            text: '▌',
            style: TextStyle(
              color: showCursor ? J.arcHot : Colors.transparent,
            ),
          ),
        ],
      ),
      style: widget.style,
      textAlign: widget.textAlign,
    );
  }
}

/// Column of hex values endlessly streaming upward.
class DataStream extends StatefulWidget {
  const DataStream({super.key, this.width = 48, this.height = 220, this.seed = 7});

  final double width;
  final double height;
  final int seed;

  @override
  State<DataStream> createState() => _DataStreamState();
}

class _DataStreamState extends State<DataStream>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 14),
  )..repeat();
  late final String _text = () {
    final rnd = math.Random(widget.seed);
    String hex() =>
        rnd.nextInt(0xFFFF).toRadixString(16).toUpperCase().padLeft(4, '0');
    return List.generate(40, (_) => '${hex()} ${hex()}').join('\n');
  }();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = JText.mono(size: 8.5, color: J.arcHot.withValues(alpha: .4),
        spacing: .4);
    const lineHeight = 12.0;
    const blockHeight = lineHeight * 40;
    return IgnorePointer(
      child: SizedBox(
        width: widget.width,
        height: widget.height,
        child: ShaderMask(
          shaderCallback: (r) => const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.transparent, Colors.white, Colors.white,
              Colors.transparent],
            stops: [0, .2, .8, 1],
          ).createShader(r),
          blendMode: BlendMode.dstIn,
          child: ClipRect(
            child: AnimatedBuilder(
              animation: _c,
              builder: (context, child) => Transform.translate(
                offset: Offset(0, -blockHeight * _c.value),
                child: child,
              ),
              child: OverflowBox(
                alignment: Alignment.topLeft,
                maxHeight: blockHeight * 2,
                child: Text(
                  '$_text\n$_text',
                  style: style.copyWith(height: lineHeight / 8.5),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ───────────────────────── Hologram globe ─────────────────────────

/// Wireframe globe floating above a projector plate with a light beam.
class HoloProjector extends StatefulWidget {
  const HoloProjector({super.key, this.size = 150, this.label});

  final double size;
  final String? label;

  @override
  State<HoloProjector> createState() => _HoloProjectorState();
}

class _HoloProjectorState extends State<HoloProjector>
    with TickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 22),
  )..repeat();
  late final AnimationController _bob = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _spin.dispose();
    _bob.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    return SizedBox(
      width: s * 1.9,
      height: s * 1.55,
      child: AnimatedBuilder(
        animation: Listenable.merge([_spin, _bob]),
        builder: (context, _) => CustomPaint(
          painter: _ProjectorPainter(
            rotation: _spin.value * math.pi * 2,
            bob: Curves.easeInOut.transform(_bob.value),
            globeRadius: s / 2,
          ),
          child: widget.label == null
              ? null
              : Align(
                  alignment: const Alignment(0, -.18),
                  child: Transform.translate(
                    offset: Offset(0, -6 * Curves.easeInOut.transform(_bob.value)),
                    child: Text(
                      widget.label!,
                      style: JText.display(
                        size: s * .2,
                        spacing: 1,
                        weight: FontWeight.w900,
                      ).copyWith(shadows: JText.glow),
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

class _ProjectorPainter extends CustomPainter {
  _ProjectorPainter({
    required this.rotation,
    required this.bob,
    required this.globeRadius,
  });

  final double rotation;
  final double bob;
  final double globeRadius;

  static const _tilt = 0.38;
  static final _cities = List.generate(14, (i) {
    final rnd = math.Random(i * 31 + 5);
    return (
      lat: (rnd.nextDouble() - .5) * math.pi * .8,
      lon: rnd.nextDouble() * math.pi * 2,
    );
  });

  ({Offset p, double z}) _project(double lat, double lon, Offset c, double r) {
    final x = math.cos(lat) * math.sin(lon + rotation);
    final y = math.sin(lat);
    final z = math.cos(lat) * math.cos(lon + rotation);
    final y2 = y * math.cos(_tilt) - z * math.sin(_tilt);
    final z2 = y * math.sin(_tilt) + z * math.cos(_tilt);
    return (p: c + Offset(x * r, -y2 * r), z: z2);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final r = globeRadius;
    final plateY = size.height - 16;
    final c = Offset(size.width / 2, plateY - r * 1.55 - bob * 6);

    // Beam
    final beam = Path()
      ..moveTo(size.width / 2 - r * 1.05, plateY)
      ..lineTo(size.width / 2 + r * 1.05, plateY)
      ..lineTo(size.width / 2 + r * .55, c.dy)
      ..lineTo(size.width / 2 - r * .55, c.dy)
      ..close();
    canvas.drawPath(
      beam,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, plateY),
          Offset(0, c.dy),
          [const Color(0x4038BDF8), const Color(0x0038BDF8)],
        ),
    );

    // Plate
    final plate = Rect.fromCenter(
      center: Offset(size.width / 2, plateY),
      width: r * 2.5,
      height: r * .5,
    );
    canvas.drawOval(
      plate,
      Paint()
        ..color = J.arc.withValues(alpha: .35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );
    canvas.drawOval(
      plate,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = J.arcHot.withValues(alpha: .8),
    );
    canvas.drawOval(
      plate.deflate(r * .12),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = J.arcHot.withValues(alpha: .35),
    );

    // Globe glow + body
    canvas.drawCircle(
      c,
      r * 1.08,
      Paint()
        ..color = J.arc.withValues(alpha: .18)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 22),
    );
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = ui.Gradient.radial(
          c - Offset(r * .3, r * .35),
          r * 1.3,
          [const Color(0x3A7DD3FC), const Color(0x0A0369A1)],
        ),
    );

    final front = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = J.arcHot.withValues(alpha: .55);
    final back = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = .8
      ..color = J.arcHot.withValues(alpha: .14);

    void drawCurve(List<({Offset p, double z})> pts) {
      for (var i = 0; i < pts.length - 1; i++) {
        final a = pts[i], b = pts[i + 1];
        canvas.drawLine(a.p, b.p, (a.z + b.z) > 0 ? front : back);
      }
    }

    // Latitudes
    for (var k = -3; k <= 3; k++) {
      final lat = k * math.pi / 8;
      drawCurve([
        for (var i = 0; i <= 48; i++)
          _project(lat, i / 48 * math.pi * 2, c, r),
      ]);
    }
    // Meridians
    for (var k = 0; k < 9; k++) {
      final lon = k * math.pi / 9;
      drawCurve([
        for (var i = 0; i <= 40; i++)
          _project(-math.pi / 2 + i / 40 * math.pi, lon, c, r),
      ]);
      drawCurve([
        for (var i = 0; i <= 40; i++)
          _project(-math.pi / 2 + i / 40 * math.pi, lon + math.pi, c, r),
      ]);
    }

    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = J.arcHot.withValues(alpha: .85),
    );

    // Cities
    for (final city in _cities) {
      final pr = _project(city.lat, city.lon, c, r);
      if (pr.z <= 0) continue;
      canvas.drawCircle(
        pr.p,
        3.2,
        Paint()
          ..color = J.ice.withValues(alpha: .35 * pr.z)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
      canvas.drawCircle(pr.p, 1.5, Paint()..color = J.ice.withValues(alpha: pr.z));
    }

    // Orbit ring with satellite
    final orbit = Rect.fromCenter(center: c, width: r * 2.7, height: r * .7);
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(-.22);
    canvas.translate(-c.dx, -c.dy);
    canvas.drawOval(
      orbit,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = J.arcHot.withValues(alpha: .4),
    );
    final sa = rotation * 2.4;
    final sat = Offset(
      c.dx + math.cos(sa) * orbit.width / 2,
      c.dy + math.sin(sa) * orbit.height / 2,
    );
    canvas.drawCircle(
      sat,
      5,
      Paint()
        ..color = J.arcHot
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    canvas.drawCircle(sat, 2.2, Paint()..color = J.ice);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ProjectorPainter old) =>
      old.rotation != rotation || old.bob != bob;
}

// ───────────────────────── Gauges & bars ─────────────────────────

/// Circular HUD gauge with animated sweep and tick marks.
class HoloGauge extends StatelessWidget {
  const HoloGauge({
    super.key,
    required this.value,
    required this.progress,
    required this.label,
    this.size = 84,
    this.color = J.arcHot,
  });

  final String value;
  final double progress;
  final String label;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: progress.clamp(0, 1).toDouble()),
          duration: const Duration(milliseconds: 1400),
          curve: Curves.easeOutCubic,
          builder: (context, p, _) => SizedBox.square(
            dimension: size,
            child: CustomPaint(
              painter: _GaugePainter(p, color),
              child: Center(
                child: FittedBox(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Text(
                      value,
                      style: JText.display(
                        size: size * .22,
                        spacing: .5,
                        weight: FontWeight.w700,
                      ).copyWith(shadows: JText.glow),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label.toUpperCase(),
          textAlign: TextAlign.center,
          style: JText.mono(size: 9.5, spacing: 1.4),
        ),
      ],
    );
  }
}

class _GaugePainter extends CustomPainter {
  _GaugePainter(this.p, this.color);

  final double p;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 4;

    final tick = Paint()
      ..strokeWidth = 1
      ..color = color.withValues(alpha: .3);
    for (var i = 0; i < 48; i++) {
      final a = i / 48 * math.pi * 2;
      final major = i % 6 == 0;
      final o = c + Offset(math.cos(a), math.sin(a)) * (r + 3);
      final inner = c + Offset(math.cos(a), math.sin(a)) * (r + (major ? -2 : 0));
      canvas.drawLine(inner, o, tick);
    }

    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..color = color.withValues(alpha: .12);
    final rect = Rect.fromCircle(center: c, radius: r - 5);
    canvas.drawArc(rect, 0, math.pi * 2, false, track);

    if (p > 0) {
      final sweep = math.pi * 2 * p;
      final arc = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..shader = SweepGradient(
          startAngle: 0,
          endAngle: math.max(sweep, .01),
          colors: [J.deep, color, J.ice],
          transform: const GradientRotation(-math.pi / 2),
        ).createShader(rect);
      canvas.drawArc(rect, -math.pi / 2, sweep, false,
          arc..maskFilter = const MaskFilter.blur(BlurStyle.solid, 3));

      final end = -math.pi / 2 + sweep;
      canvas.drawCircle(
        c + Offset(math.cos(end), math.sin(end)) * (r - 5),
        3.5,
        Paint()
          ..color = J.ice
          ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 4),
      );
    }

    canvas.drawCircle(
      c,
      r - 13,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = .8
        ..color = color.withValues(alpha: .25),
    );
  }

  @override
  bool shouldRepaint(_GaugePainter old) => old.p != p || old.color != color;
}

/// Labelled horizontal energy bar.
class HoloBar extends StatelessWidget {
  const HoloBar({
    super.key,
    required this.label,
    required this.value,
    required this.ratio,
    this.caption,
    this.delay = Duration.zero,
  });

  final String label;
  final String value;
  final double ratio;
  final String? caption;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(label, style: JText.body(size: 14.5,
                    weight: FontWeight.w500)),
              ),
              if (caption != null)
                Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: Text(caption!, style: JText.mono(size: 10)),
                ),
              Text(value,
                  style: JText.display(size: 14, spacing: 1)
                      .copyWith(color: J.arcHot, shadows: JText.glow)),
            ],
          ),
          const SizedBox(height: 7),
          LayoutBuilder(
            builder: (context, box) => TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: ratio.isNaN ? 0 : ratio.clamp(0, 1)),
              duration: const Duration(milliseconds: 1200) + delay,
              curve: Curves.easeOutCubic,
              builder: (context, v, _) => Stack(
                children: [
                  Container(
                    height: 6,
                    decoration: BoxDecoration(
                      color: J.lineSoft,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Container(
                    height: 6,
                    width: box.maxWidth * v,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                      gradient: const LinearGradient(
                        colors: [J.deep, J.arc, J.ice],
                      ),
                      boxShadow: const [
                        BoxShadow(color: Color(0x997DD3FC), blurRadius: 10),
                      ],
                    ),
                  ),
                  for (var i = 1; i < 20; i++)
                    Positioned(
                      left: box.maxWidth * i / 20,
                      top: 0,
                      bottom: 0,
                      child: Container(width: 1.5, color: J.bg1),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────── Shell chrome ─────────────────────────

class PulseDot extends StatefulWidget {
  const PulseDot({super.key, this.color = J.ok, this.size = 7});

  final Color color;
  final double size;

  @override
  State<PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<PulseDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) => SizedBox.square(
        dimension: widget.size * 2.6,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: widget.size * (1 + 1.6 * _c.value),
              height: widget.size * (1 + 1.6 * _c.value),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: widget.color.withValues(alpha: 1 - _c.value),
                ),
              ),
            ),
            Container(
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.color,
                boxShadow: [BoxShadow(color: widget.color, blurRadius: 8)],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LiveClock extends StatefulWidget {
  const LiveClock({super.key, required this.style});

  final TextStyle style;

  @override
  State<LiveClock> createState() => _LiveClockState();
}

class _LiveClockState extends State<LiveClock> {
  late Timer _t;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _t.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String two(int n) => n.toString().padLeft(2, '0');
    return Text(
      '${two(_now.hour)}:${two(_now.minute)}:${two(_now.second)}',
      style: widget.style,
    );
  }
}

class HoloNavItem {
  const HoloNavItem(this.icon, this.label);

  final IconData icon;
  final String label;
}

/// Floating glass capsule navigation.
class HoloNavBar extends StatelessWidget {
  const HoloNavBar({
    super.key,
    required this.items,
    required this.index,
    required this.onSelect,
  });

  final List<HoloNavItem> items;
  final int index;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(999),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: Container(
            height: 66,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              color: const Color(0xC8030E1E),
              border: Border.all(color: J.line),
              boxShadow: const [
                BoxShadow(color: Color(0x3338BDF8), blurRadius: 30),
              ],
            ),
            child: Row(
              children: [
                for (var i = 0; i < items.length; i++)
                  Expanded(
                    child: _NavButton(
                      item: items[i],
                      active: i == index,
                      onTap: () {
                        if (i == index) return;
                        HapticFeedback.selectionClick();
                        onSelect(i);
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.item,
    required this.active,
    required this.onTap,
  });

  final HoloNavItem item;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkResponse(
      onTap: onTap,
      radius: 34,
      highlightColor: Colors.transparent,
      splashColor: J.arc.withValues(alpha: .2),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOut,
            width: 38,
            height: 30,
            decoration: BoxDecoration(
              shape: BoxShape.rectangle,
              borderRadius: BorderRadius.circular(999),
              gradient: active
                  ? const RadialGradient(
                      colors: [Color(0x707DD3FC), Color(0x007DD3FC)],
                    )
                  : null,
              boxShadow: active
                  ? const [BoxShadow(color: Color(0x557DD3FC), blurRadius: 16)]
                  : null,
            ),
            child: Icon(
              item.icon,
              size: 20,
              color: active ? J.ice : J.muted.withValues(alpha: .7),
            ),
          ),
          const SizedBox(height: 3),
          AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 260),
            style: JText.mono(
              size: 9,
              spacing: .8,
              color: active ? J.ice : J.muted.withValues(alpha: .65),
              weight: active ? FontWeight.w700 : FontWeight.w400,
            ),
            child: Text(item.label.toUpperCase(), maxLines: 1),
          ),
        ],
      ),
    );
  }
}

/// One-shot scan flash played over content when the tab changes.
class ScanFlash extends StatefulWidget {
  const ScanFlash({super.key, required this.trigger});

  final int trigger;

  @override
  State<ScanFlash> createState() => _ScanFlashState();
}

class _ScanFlashState extends State<ScanFlash>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );

  @override
  void didUpdateWidget(ScanFlash old) {
    super.didUpdateWidget(old);
    if (old.trigger != widget.trigger) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          if (!_c.isAnimating) return const SizedBox.shrink();
          final t = Curves.easeInOut.transform(_c.value);
          return CustomPaint(
            size: Size.infinite,
            painter: _FlashPainter(t),
          );
        },
      ),
    );
  }
}

class _FlashPainter extends CustomPainter {
  _FlashPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height * t;
    final fade = math.sin(t * math.pi);
    final band = Rect.fromLTWH(0, y - 90, size.width, 90);
    canvas.drawRect(
      band,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            J.arc.withValues(alpha: 0),
            J.arc.withValues(alpha: .16 * fade),
          ],
        ).createShader(band),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, y, size.width, 2),
      Paint()
        ..color = J.ice.withValues(alpha: .8 * fade)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
  }

  @override
  bool shouldRepaint(_FlashPainter old) => old.t != t;
}

/// Fades and slides a child in after [delay] — used for staggered boot-up.
class BootIn extends StatefulWidget {
  const BootIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.offset = 14,
  });

  final Widget child;
  final Duration delay;
  final double offset;

  @override
  State<BootIn> createState() => _BootInState();
}

class _BootInState extends State<BootIn> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(widget.delay, () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final t = Curves.easeOutCubic.transform(_c.value);
        final flicker = _c.value < .5 && (_c.value * 20).floor().isOdd ? .4 : 1.0;
        return Opacity(
          opacity: t * flicker,
          child: Transform.translate(
            offset: Offset(0, widget.offset * (1 - t)),
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}

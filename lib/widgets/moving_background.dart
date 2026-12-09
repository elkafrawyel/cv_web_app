import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'reveal.dart';

/// Soft clouds of color and app-icon shapes drifting around behind the content.
class MovingBackground extends StatelessWidget {
  /// Blends the bottom edge into this color, when given.
  final Color? fadeTo;

  const MovingBackground({super.key, this.fadeTo});

  @override
  Widget build(BuildContext context) {
    final glow = context.colors.glow;
    return IgnorePointer(
      child: RepaintBoundary(
        child: AmbientMotion(
          builder: (context, seconds) => CustomPaint(
            size: Size.infinite,
            painter: _BackgroundPainter(seconds, glow: glow, fadeTo: fadeTo),
          ),
        ),
      ),
    );
  }
}

/// Circles around [x], [y] (shares of the area), by [dx], [dy], once every [period] seconds.
typedef _Drift = ({double x, double y, double dx, double dy, int period, double phase, double size, Color color});

class _BackgroundPainter extends CustomPainter {
  static const _blue = Color(0xFF2563EB);
  static const _orange = Color(0xFFFF9500);
  static const _cyan = Color(0xFF06B6D4);
  static const _violet = Color(0xFF8B5CF6);

  // Sizes are shares of the longest side. Periods have to divide AmbientMotion's.
  static const List<_Drift> _clouds = [
    (x: 0.15, y: 0.20, dx: 0.16, dy: 0.22, period: 19, phase: 0.0, size: 0.34, color: _blue),
    (x: 0.80, y: 0.25, dx: 0.14, dy: 0.20, period: 24, phase: 0.4, size: 0.32, color: _violet),
    (x: 0.65, y: 0.80, dx: 0.22, dy: 0.16, period: 21, phase: 0.7, size: 0.30, color: _orange),
    (x: 0.25, y: 0.85, dx: 0.18, dy: 0.18, period: 28, phase: 0.2, size: 0.32, color: _cyan),
  ];

  // Sizes are in pixels
  static const List<_Drift> _shapes = [
    (x: 0.05, y: 0.12, dx: 0.03, dy: 0.06, period: 14, phase: 0.1, size: 34, color: _blue),
    (x: 0.46, y: 0.10, dx: 0.05, dy: 0.05, period: 19, phase: 0.5, size: 26, color: _orange),
    (x: 0.95, y: 0.14, dx: 0.03, dy: 0.08, period: 20, phase: 0.8, size: 42, color: _cyan),
    (x: 0.54, y: 0.52, dx: 0.03, dy: 0.12, period: 24, phase: 0.3, size: 30, color: _violet),
    (x: 0.42, y: 0.88, dx: 0.07, dy: 0.05, period: 21, phase: 0.6, size: 38, color: _blue),
    (x: 0.04, y: 0.90, dx: 0.03, dy: 0.05, period: 15, phase: 0.9, size: 28, color: _orange),
    (x: 0.93, y: 0.84, dx: 0.04, dy: 0.07, period: 19, phase: 0.2, size: 32, color: _violet),
  ];

  final Animation<double> seconds;
  final double glow;
  final Color? fadeTo;

  _BackgroundPainter(this.seconds, {required this.glow, required this.fadeTo}) : super(repaint: seconds);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final bounds = Offset.zero & size;
    canvas.save();
    canvas.clipRect(bounds);

    for (final cloud in _clouds) {
      final area = Rect.fromCircle(center: _position(cloud, size), radius: cloud.size * size.longestSide);
      final color = cloud.color.withValues(alpha: glow);
      final shader = RadialGradient(
        colors: [
          color,
          color.withValues(alpha: color.a * 0.45),
          color.withValues(alpha: 0),
        ],
        stops: const [0, 0.5, 1],
      ).createShader(area);
      canvas.drawRect(area, Paint()..shader = shader);
    }

    for (final shape in _shapes) {
      // Where text fills the width, only the edges have room for them
      if (size.width <= 960 && shape.x > 0.1 && shape.x < 0.9) continue;
      final center = _position(shape, size);
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(0.5 * math.sin(_angle(shape)));
      final icon = RRect.fromRectAndRadius(
        Rect.fromCircle(center: Offset.zero, radius: shape.size / 2),
        Radius.circular(shape.size * 0.27),
      );
      canvas.drawRRect(icon, Paint()..color = shape.color.withValues(alpha: 0.12));
      canvas.drawRRect(
        icon,
        Paint()
          ..color = shape.color.withValues(alpha: 0.35)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
      canvas.restore();
    }

    final fadeTo = this.fadeTo;
    if (fadeTo != null) {
      final fade = Rect.fromLTRB(0, math.max(0, size.height - 140), size.width, size.height);
      final shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [fadeTo.withValues(alpha: 0), fadeTo],
      ).createShader(fade);
      canvas.drawRect(fade, Paint()..shader = shader);
    }
    canvas.restore();
  }

  double _angle(_Drift drift) => 2 * math.pi * (seconds.value / drift.period + drift.phase);

  Offset _position(_Drift drift, Size size) {
    final angle = _angle(drift);
    return Offset((drift.x + drift.dx * math.cos(angle)) * size.width, (drift.y + drift.dy * math.sin(angle)) * size.height);
  }

  @override
  bool shouldRepaint(_BackgroundPainter old) => old.glow != glow || old.fadeTo != fadeTo;
}

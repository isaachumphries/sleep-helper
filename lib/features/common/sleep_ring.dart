import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// A ring showing recorded sleep against the goal, with the figure in the
/// middle. The arc is capped at a full turn so an unusually long night reads as
/// "complete" rather than wrapping around and looking like a short one.
class SleepRing extends StatelessWidget {
  const SleepRing({
    super.key,
    required this.progress,
    required this.color,
    required this.centre,
    this.caption,
    this.size = 208,
  });

  /// Fraction of the goal that was met. Values above 1 are clamped.
  final double progress;
  final Color color;
  final Widget centre;
  final Widget? caption;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RingPainter(
          progress: progress.clamp(0, 1).toDouble(),
          color: color,
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              centre,
              if (caption != null) ...[const SizedBox(height: 6), caption!],
            ],
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  static const double _strokeWidth = 12;
  static const double _startAngle = -math.pi / 2;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height)
        .deflate(_strokeWidth / 2 + 2);

    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = AppColors.outline.withValues(alpha: 0.55);

    canvas.drawArc(rect, _startAngle, math.pi * 2, false, track);

    if (progress <= 0) return;

    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strokeWidth
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        startAngle: 0,
        endAngle: math.pi * 2,
        colors: [color.withValues(alpha: 0.55), color],
        transform: const GradientRotation(_startAngle),
      ).createShader(rect);

    canvas.drawArc(rect, _startAngle, math.pi * 2 * progress, false, arc);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.color != color;
}

// lib/src/painters/arc_painter.dart

import 'package:flutter/material.dart';
import '../core/models.dart';

/// Custom painter that draws animated sketch-style arcs (circles/ellipses).
///
/// Refactored to use [RoughEntity] to avoid re-generating paths per frame.
class ArcPainter extends CustomPainter {
  /// List of arcs to draw.
  final List<RoughEntity> entities;

  /// Current animation progress (0.0 to 1.0).
  final double progress;

  /// Stroke color.
  final Color color;

  /// Stroke width of the arc.
  final double strokeWidth;

  ArcPainter({
    required this.entities,
    required this.progress,
    required this.color,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round;

    for (final entity in entities) {
      // Compute the local animation progress for this arc
      final localProgress = ((progress - entity.fromProgress) /
              (entity.toProgress - entity.fromProgress))
          .clamp(0.0, 1.0);

      if (localProgress <= 0) continue;

      // If fully visible, draw the full path
      if (localProgress >= 1.0) {
        canvas.drawPath(entity.path, paint);
        continue;
      }

      // If partially visible, use path metrics
      final revealedLength = entity.totalLength * localProgress;

      final clippedPath = Path();
      double currentLength = 0.0;

      for (final metric in entity.metrics) {
        final remaining = revealedLength - currentLength;
        if (remaining <= 0) break;

        final drawLength = remaining.clamp(0.0, metric.length);
        clippedPath.addPath(metric.extractPath(0, drawLength), Offset.zero);
        currentLength += drawLength;
      }

      canvas.drawPath(clippedPath, paint);
    }
  }

  @override
  bool shouldRepaint(covariant ArcPainter oldDelegate) {
    return progress != oldDelegate.progress ||
        color != oldDelegate.color ||
        strokeWidth != oldDelegate.strokeWidth ||
        entities != oldDelegate.entities;
  }
}

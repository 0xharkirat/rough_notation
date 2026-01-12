// lib/src/painters/line_painter.dart

import 'package:flutter/material.dart';
import '../core/models.dart';

/// Custom painter responsible for drawing animated sketch-style lines.
///
/// Refactored to use pre-generated [RoughEntity] for better performance.
class LinePainter extends CustomPainter {
  /// List of pre-generated rough path entities.
  final List<RoughEntity> entities;

  /// Color of the lines.
  final Color color;

  /// Current animation progress from 0.0 to 1.0.
  final double progress;

  /// Stroke width of the lines.
  final double strokeWidth;

  /// Stroke cap style for the line ends.
  final StrokeCap strokeCap;

  LinePainter({
    required this.entities,
    required this.color,
    required this.progress,
    this.strokeWidth = 2.0,
    this.strokeCap = StrokeCap.round,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = strokeCap;

    for (final entity in entities) {
      // Skip if progress hasn't reached this segment
      if (progress < entity.fromProgress) continue;

      // Calculate local progress relative to the segment's range
      final localProgress = ((progress - entity.fromProgress) /
              (entity.toProgress - entity.fromProgress))
          .clamp(0.0, 1.0);

      // If fully visible, draw the full path (optimization)
      if (localProgress >= 1.0) {
        canvas.drawPath(entity.path, paint);
        continue;
      }

      // If partially visible, calculate the clipped path
      // We use the pre-calculated totalLength to avoid iterating metrics multiple times if possible,
      // but to extract path we still need to iterate.

      final revealedLength = entity.totalLength * localProgress;

      final clippedPath = Path();
      double currentLength = 0.0;

      // Use cached metrics
      for (final metric in entity.metrics) {
        final remaining = revealedLength - currentLength;
        // If we have already drawn enough, stop
        if (remaining <= 0) break;

        final drawLength = remaining.clamp(0.0, metric.length);

        clippedPath.addPath(metric.extractPath(0, drawLength), Offset.zero);
        currentLength += drawLength;
      }

      canvas.drawPath(clippedPath, paint);
    }
  }

  @override
  bool shouldRepaint(covariant LinePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.entities != entities;
  }
}

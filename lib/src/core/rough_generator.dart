import 'dart:math';
import 'dart:ui';
import 'models.dart';

class RoughGenerator {
  /// Generates a randomized "rough" path for a straight line.
  static RoughEntity generateLine(
    SketchLine line,
    Random rand, {
    int iterations = 1,
  }) {
    final dx = line.end.dx - line.start.dx;
    final dy = line.end.dy - line.start.dy;
    final path = Path();

    // Move to start only once if we want a continuous path,
    // but here we might want separate strokes.
    // Let's just accumulate them in one path object for simplicity.

    for (int it = 0; it < iterations; it++) {
      final segments = rand.nextInt(6) + 4; // Randomly split into 4–9 segments
      path.moveTo(line.start.dx, line.start.dy); // Start each iteration fresh

      for (int i = 1; i <= segments; i++) {
        final t = i / segments;
        final x = line.start.dx + dx * t;
        final y = line.start.dy + dy * t + line.yOffset;

        final jitterX = rand.nextDouble() * 4 - 2;
        final jitterY = rand.nextDouble() * 4 - 2;

        path.lineTo(x + jitterX, y + jitterY);
      }
    }

    return RoughEntity(
      path: path,
      fromProgress: line.fromProgress,
      toProgress: line.toProgress,
    );
  }

  /// Generates a randomized "rough" path for an arc/circle.
  static RoughEntity generateArc(
    SketchArc arc,
    Random rand, {
    int iterations = 1,
  }) {
    // Center and radii
    final rX = arc.bounds.width / 2;
    final rY = arc.bounds.height / 2;
    final cx = arc.bounds.left + rX;
    final cy = arc.bounds.top + rY;

    final totalSweep = arc.toAngle - arc.fromAngle;
    const fullSteps = 120; // Resolution of the arc

    final path = Path();

    // We generate the full path here.
    // The painter will handle clipping based on progress using path metrics.

    for (int it = 0; it < iterations; it++) {
      bool started = false;
      for (int j = 0; j <= fullSteps; j++) {
        final t = j / fullSteps;

        final angle = arc.fromAngle + (arc.clockwise ? 1 : -1) * totalSweep * t;

        // Add slight jitter to angle and radius
        final jitterAngle = angle + (rand.nextDouble() - 0.5) * 0.04;
        final radiusJitterX = rX * (0.985 + rand.nextDouble() * 0.03);
        final radiusJitterY = rY * (0.985 + rand.nextDouble() * 0.03);

        final x = cx + radiusJitterX * cos(jitterAngle);
        final y = cy + radiusJitterY * sin(jitterAngle);

        if (!started) {
          path.moveTo(x, y);
          started = true;
        } else {
          path.lineTo(x, y);
        }
      }
    }

    if (arc.toAngle - arc.fromAngle >= 2 * pi &&
        arc.bounds.width == arc.bounds.height) {
      path.close();
    }

    return RoughEntity(
      path: path,
      fromProgress: arc.fromProgress,
      toProgress: arc.toProgress,
    );
  }
}

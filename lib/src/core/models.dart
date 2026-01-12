import 'dart:math';
import 'dart:ui';

/// Represents a single sketch-style line segment configuration.
class SketchLine {
  final Offset start;
  final Offset end;
  final double fromProgress;
  final double toProgress;
  final int yOffset;

  const SketchLine({
    required this.start,
    required this.end,
    this.fromProgress = 0.0,
    this.toProgress = 1.0,
    this.yOffset = 0,
  });
}

/// Represents a sketch-style arc configuration.
class SketchArc {
  final Rect bounds;
  final double fromAngle;
  final double toAngle;
  final double fromProgress;
  final double toProgress;
  final bool clockwise;

  const SketchArc({
    required this.bounds,
    this.fromAngle = 0,
    this.toAngle = 2 * pi,
    this.fromProgress = 0,
    this.toProgress = 1,
    this.clockwise = true,
  });
}

/// A wrapper around a generated [Path] with pre-calculated metrics.
/// This prevents re-calculating path metrics on every frame.
class RoughEntity {
  final Path path;
  final double fromProgress;
  final double toProgress;

  late final double _totalLength;
  double get totalLength => _totalLength;

  List<PathMetric>? _metrics;
  List<PathMetric> get metrics => _metrics ??= path.computeMetrics().toList();

  RoughEntity({
    required this.path,
    required this.fromProgress,
    required this.toProgress,
  }) {
    _totalLength = path.computeMetrics().fold(0.0, (s, m) => s + m.length);
  }
}

/// A simple cache holder for rough entities to avoid regeneration.
class RoughCache {
  Size? lastSize;
  int? lastIterations;
  List<RoughEntity>? entities;
}

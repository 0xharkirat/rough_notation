import 'dart:ui';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:rough_notation/src/core/models.dart';
import 'package:rough_notation/src/core/rough_generator.dart';

void main() {
  group('RoughGenerator', () {
    test('generateLine returns a valid RoughEntity', () {
      final line = SketchLine(
        start: const Offset(0, 0),
        end: const Offset(100, 0),
      );
      final random = Random(12345);
      final entity = RoughGenerator.generateLine(line, random);

      expect(entity.path, isNotNull);
      expect(entity.metrics, isNotNull);
      expect(entity.metrics.length, greaterThan(0));
      expect(entity.totalLength, greaterThan(0));
      expect(entity.fromProgress, 0.0);
      expect(entity.toProgress, 1.0);
    });

    test('generateLine produces consistent results with same seed', () {
      final line = SketchLine(
        start: const Offset(0, 0),
        end: const Offset(100, 0),
      );

      final random1 = Random(42);
      final entity1 = RoughGenerator.generateLine(
        line,
        Random(123),
        iterations: 1,
      );
      final random2 = Random(42);
      final entity2 = RoughGenerator.generateLine(line, random2);

      // Path metrics should be identical
      expect(entity1.totalLength, equals(entity2.totalLength));
      expect(entity1.metrics.length, equals(entity2.metrics.length));
    });

    test('generateLine respects iterations', () {
      final line = SketchLine(
        start: const Offset(0, 0),
        end: const Offset(100, 0),
      );
      final random = Random(123);

      final entity1 = RoughGenerator.generateLine(
        line,
        Random(123),
        iterations: 1,
      );
      final entity2 = RoughGenerator.generateLine(
        line,
        Random(123),
        iterations: 2,
      );
      final entity3 = RoughGenerator.generateLine(
        line,
        Random(123),
        iterations: 3,
      );

      // More iterations should result in roughly 2x, 3x length
      // Because randomness is deterministic with same seed, the first iteration of entity2
      // should match entity1, but we reset random each call, so we must be careful.
      // Actually, passing new Random(123) to each call ensures deterministic sequence.
      // Wait, inside generateLineloop:
      // for inputs:
      // it=0: random calls are made.
      // it=1: more random calls.

      // So entity2 should be strictly larger than entity1
      expect(entity2.totalLength, greaterThan(entity1.totalLength));
      expect(entity3.totalLength, greaterThan(entity2.totalLength));

      // Check approximate scaling (rough jitter makes it inexact, but heavily correlated)
      // Length ~ 100 * iterations
      expect(entity1.totalLength, closeTo(100, 20));
      expect(entity2.totalLength, closeTo(200, 40));
    });

    test('generateLine with 0 iterations returns empty path', () {
      final line = SketchLine(
        start: const Offset(0, 0),
        end: const Offset(100, 0),
      );
      final entity = RoughGenerator.generateLine(
        line,
        Random(1),
        iterations: 0,
      );
      expect(entity.metrics.length, 0);
      expect(entity.totalLength, 0.0);
    });

    test('generateArc returns a valid RoughEntity', () {
      final arc = SketchArc(
        bounds: Rect.fromLTWH(0, 0, 100, 100),
        fromAngle: 0,
        toAngle: pi,
      );
      final entity = RoughGenerator.generateArc(arc, Random(12345));

      expect(entity.path, isNotNull);
      expect(entity.metrics, isNotNull);
      expect(entity.metrics.length, greaterThan(0));
      expect(entity.totalLength, greaterThan(0));
    });

    test('generateArc produces consistent results with same seed', () {
      final arc = SketchArc(bounds: Rect.fromLTWH(0, 0, 50, 50));

      final random1 = Random(99);
      final entity1 = RoughGenerator.generateArc(arc, random1);

      final random2 = Random(99);
      final entity2 = RoughGenerator.generateArc(arc, random2);

      expect(entity1.totalLength, equals(entity2.totalLength));
      expect(entity1.metrics.length, equals(entity2.metrics.length));
    });

    test('generateArc respects iterations', () {
      final arc = SketchArc(
        bounds: Rect.fromLTWH(0, 0, 100, 100), // Circumference ~ 314
        fromAngle: 0,
        toAngle: 2 * pi,
      );

      final entity1 = RoughGenerator.generateArc(
        arc,
        Random(999),
        iterations: 1,
      );
      final entity2 = RoughGenerator.generateArc(
        arc,
        Random(999),
        iterations: 2,
      );

      expect(entity2.totalLength, greaterThan(entity1.totalLength));
      expect(entity1.totalLength, closeTo(314, 30));
      expect(entity2.totalLength, closeTo(628, 60));
    });
  });
}

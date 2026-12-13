import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:midad/ink/stroke.dart';

void main() {
  test('stroke points encode and decode losslessly enough', () {
    final stroke = Stroke(
      tool: 'pen',
      color: const Color(0xFF112233),
      width: 2.5,
      opacity: 0.9,
      points: const <InkPoint>[
        InkPoint(12.34, 56.78, 0.25),
        InkPoint(90.12, 34.56, 0.95),
      ],
    );
    final encoded = stroke.encodePoints();
    final decoded = Stroke.decodePoints(encoded);
    expect(decoded.length, 2);
    expect(decoded.first.x, closeTo(12.3, 0.05));
    expect(decoded.last.y, closeTo(34.6, 0.05));
    expect(decoded.last.pressure, closeTo(0.95, 0.01));
  });

  test('hit testing finds nearby ink only', () {
    final stroke = Stroke(
      tool: 'pen',
      color: const Color(0xFF000000),
      width: 4,
      opacity: 1,
      points: const <InkPoint>[
        InkPoint(0, 0, 0.5),
        InkPoint(100, 0, 0.5),
      ],
    );
    expect(strokeHitsPoint(stroke, const Offset(50, 1), 4), isTrue);
    expect(strokeHitsPoint(stroke, const Offset(50, 40), 4), isFalse);
    expect(strokeHitsPoint(stroke, const Offset(-20, 0), 4), isFalse);
  });

  test('pressure drives width between a floor and a ceiling', () {
    expect(pressureWidthFactor(0, usePressure: true), closeTo(0.45, 0.01));
    expect(pressureWidthFactor(1, usePressure: true), closeTo(1.3, 0.01));
    expect(pressureWidthFactor(0.5, usePressure: true), greaterThan(0.6));
    expect(pressureWidthFactor(0, usePressure: false), 1);
    expect(pressureWidthFactor(1, usePressure: false), 1);
  });

  test('thinning drops points that are too close', () {
    final points = <InkPoint>[
      const InkPoint(0, 0, 0.5),
      const InkPoint(0.2, 0.1, 0.5),
      const InkPoint(6, 0, 0.5),
      const InkPoint(6.1, 0, 0.5),
      const InkPoint(20, 0, 0.5),
    ];
    final thinned = thinPoints(points);
    expect(thinned.length, 3);
    expect(thinned.last.x, 20);
  });
}

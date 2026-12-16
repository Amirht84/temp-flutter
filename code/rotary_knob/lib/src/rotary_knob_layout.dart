import 'dart:math';
import 'package:flutter/material.dart';
import 'rotary_knob_style.dart';


class RotaryKnobLayout {
  const RotaryKnobLayout._({
    required this.center,
    required this.outerRadius,
    required this.mainRadius,
    required this.innerRadius,
    required this.innerBorderRadius,
    required this.majorTickStartRadius,
    required this.majorTickEndRadius,
    required this.minorTickStartRadius,
    required this.minorTickEndRadius,
    required this.startAngle,
    required this.currentAngle,
    required this.endAngle,
    required this.minorDivisions,
    required this.majorDivisions
  });

  factory RotaryKnobLayout.calculate({
    required Size size,
    required double value,
    required double minValue,
    required double maxValue,
    required double startAngleDegrees,
    required double sweepAngleDegrees,
    required RotaryKnobAppearance appearance,
  }) {
    final outerRadius = min(size.width, size.height) / 2;

    final center = Offset(
      size.width / 2,
      size.height / 2,
    );

    final mainRadius =
        outerRadius * appearance.mainCircleFactor;

    final innerRadius =
        outerRadius * appearance.innerCircleFactor;
    
    final innerBorderRadius =
        outerRadius * appearance.innerBorderFactor;

    final minorTickStartRadius =
        outerRadius * appearance.minorTickStartFactor;

    final minorTickEndRadius =
        outerRadius * appearance.minorTickEndFactor;

    final majorTickStartRadius = 
        outerRadius * appearance.majorTickStartFactor;
      
    final majorTickEndRadius =
        outerRadius * appearance.majorTickEndFactor;

    final startAngle =
        _degreesToRadians(startAngleDegrees);

    final sweepAngle =
        _degreesToRadians(sweepAngleDegrees);


    final normalizedValue =
        ((value - minValue) / (maxValue - minValue))
            .clamp(0.0, 1.0);


    final currentAngle =
        startAngle + (sweepAngle * normalizedValue);


    final endAngle =
        startAngle + sweepAngle;


    return RotaryKnobLayout._(
      center: center,
      outerRadius: outerRadius,
      mainRadius: mainRadius,
      innerRadius: innerRadius,
      innerBorderRadius: innerBorderRadius,
      majorTickStartRadius: majorTickStartRadius,
      majorTickEndRadius: majorTickEndRadius,
      minorTickStartRadius: minorTickStartRadius,
      minorTickEndRadius: minorTickEndRadius,
      startAngle: startAngle,
      currentAngle: currentAngle,
      endAngle: endAngle,
      majorDivisions: appearance.majorDivisions,
      minorDivisions: appearance.minorDivisions
    );
  }


  final Offset center;

  final double outerRadius;
  final double mainRadius;
  final double innerRadius;
  final double innerBorderRadius;

  final double majorTickStartRadius;
  final double majorTickEndRadius;
  final double minorTickStartRadius;
  final double minorTickEndRadius;


  final double startAngle;
  final double currentAngle;
  final double endAngle;

  final double majorDivisions;
  final double minorDivisions;

  double get sweepAngle =>
      endAngle - startAngle;


  Offset pointOnCircle(
    double radius,
    double angle,
  ) {
    return Offset(
      center.dx + radius * cos(angle),
      center.dy + radius * sin(angle),
    );
  }


  Offset get indicatorPoint =>
      pointOnCircle(
        mainRadius,
        currentAngle,
      );


  Offset pointAtStartAngle() =>
      pointOnCircle(
        outerRadius,
        startAngle,
      );


  Offset pointAtEndAngle() =>
      pointOnCircle(
        outerRadius,
        endAngle,
      );

  Iterable<double> get majorTickAngles sync* {
    if (majorDivisions <= 0) {
      return;
    }

    final divisionAngle = sweepAngle / majorDivisions;

    for (int i = 1; i < majorDivisions; i++) {
      yield startAngle + divisionAngle * i;
    }
  }


  Iterable<double> get minorTickAngles sync* {
    if (majorDivisions <= 0 || minorDivisions <= 0) {
      return;
    }

    final majorDivisionAngle = sweepAngle / majorDivisions;
    final minorDivisionAngle =
        majorDivisionAngle / minorDivisions;

    for (int majorIndex = 0;
        majorIndex < majorDivisions;
        majorIndex++) {

      final majorStartAngle =
          startAngle + majorDivisionAngle * majorIndex;

      for (int minorIndex = 1;
          minorIndex < minorDivisions;
          minorIndex++) {

        yield majorStartAngle +
            minorDivisionAngle * minorIndex;
      }
    }
  }

  Offset majorTickStartPoint(double angle) =>
      pointOnCircle(
        majorTickStartRadius,
        angle,
      );


  Offset majorTickEndPoint(double angle) =>
      pointOnCircle(
        majorTickEndRadius,
        angle,
      );
  
  Offset minorTickStartPoint(double angle) =>
      pointOnCircle(
        minorTickStartRadius, 
        angle
      );
  
  Offset minorTickEndPoint(double angle) =>
      pointOnCircle(
        minorTickEndRadius,
        angle
      );

  double degreesByCenter(Offset point) {
    final dx = point.dx - center.dx;
    final dy = point.dy - center.dy;

    return atan2(dy, dx);
  }

  double _normalizeAngle(double angle){
    while(angle > pi) {
      angle -= 2 * pi;
    }
    while(angle < -pi) {
      angle += 2 * pi;
    }

    return angle;
  }

  double angleToValue(double angleDelta, double valueRange) {
    final angleRatio = _normalizeAngle(angleDelta) / sweepAngle;
    return valueRange * angleRatio;
  }
  static double _degreesToRadians(double degrees) =>
      degrees * pi / 180;
}
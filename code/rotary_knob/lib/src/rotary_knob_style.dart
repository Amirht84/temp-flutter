import 'package:flutter/material.dart';

class RotaryKnobStyle {
  const RotaryKnobStyle({
    this.normal = const RotaryKnobAppearance(),
    this.pressed = const RotaryKnobAppearance()
  });

  final RotaryKnobAppearance normal;
  final RotaryKnobAppearance pressed;
}


class RotaryKnobAppearance {
  const RotaryKnobAppearance({
    this.surfaceColor = const Color(0xFFFFFFFF),
    this.mainBorderColor = const Color(0xFFE0E0E0),
    this.innerBorderColor = const Color(0xFFE0E0E0),
    this.indicatorColor = const Color(0xFF2196F3),
    this.boundryColor = const Color(0xFF2196F3),
    this.minorTickColor = const Color(0xFFBDBDBD),
    this.majorTickColor = const Color(0xFFBDBDBD),
    this.shadowColor = const Color(0x40000000),

    this.mainBorderWidth = 2.0,
    this.innerBorderWidth = 1.0,
    this.indicatorWidth = 4.0,
    this.boundryWidth = 4.0,
    this.minorTickWidth = 1.0,
    this.majorTickWidth = 1.2,

    this.shadowBlurRadius = 10.0,

    this.mainCircleFactor = 0.8,
    this.innerCircleFactor = 0.25,
    this.innerBorderFactor = 0.5,
    this.indicatorLengthFactor = 1.0,

    this.minorTickStartFactor = 0.85,
    this.minorTickEndFactor = 0.95,

    this.majorTickStartFactor = 0.85,
    this.majorTickEndFactor = 1.0,

    this.majorDivisions = 0,
    this.minorDivisions = 0,
  });
  final Color surfaceColor;
  final Color mainBorderColor;
  final Color innerBorderColor;
  final Color indicatorColor;
  final Color boundryColor;
  final Color minorTickColor;
  final Color majorTickColor;
  final Color shadowColor;

  final double mainBorderWidth;
  final double innerBorderWidth;
  final double indicatorWidth;
  final double boundryWidth;
  final double minorTickWidth;
  final double majorTickWidth;

  final double shadowBlurRadius;

  final double mainCircleFactor;
  final double innerCircleFactor;
  final double innerBorderFactor;
  final double indicatorLengthFactor;

  final double minorTickStartFactor;
  final double minorTickEndFactor;
  final double majorTickStartFactor;
  final double majorTickEndFactor;

  final double majorDivisions;
  final double minorDivisions;
}
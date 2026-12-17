import 'package:flutter/material.dart';
import 'package:rotary_knob/src/rotary_knob_layout.dart';
import 'package:rotary_knob/src/rotary_knob_style.dart';

class RotaryKnobPainter extends CustomPainter {

  const RotaryKnobPainter({
    required this.layout,
    required this.appearance,
  });

  final RotaryKnobLayout layout;
  final RotaryKnobAppearance appearance;

  @override
  bool hitTest(Offset position) =>
      (position - layout.center).distance <= layout.mainRadius;

  Paint get _boundryPaint {
    return Paint()
      ..color = appearance.boundryColor
      ..strokeWidth = appearance.boundryWidth
      ..strokeCap = StrokeCap.round;
  }
  Paint get _surfacePaint {
    return Paint()
      ..color = appearance.surfaceColor
      ..style = PaintingStyle.fill;
  }
  Paint get _mainBorderPaint {
    return Paint()
      ..color = appearance.mainBorderColor
      ..strokeWidth = appearance.mainBorderWidth
      ..style = PaintingStyle.stroke;
  }

  Paint get _innerBorderPaint {
    return Paint()
      ..color = appearance.innerBorderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = appearance.innerBorderWidth;
  }
  Paint get _indicatorPaint {
    return Paint()
      ..color = appearance.indicatorColor
      ..strokeWidth = appearance.indicatorWidth
      ..strokeCap = StrokeCap.round;
  }
  Paint get _minorTickPaint {
    return Paint()
      ..color = appearance.minorTickColor
      ..strokeWidth = appearance.minorTickWidth
      ..strokeCap = StrokeCap.round;
  }
  Paint get _majorTickPaint {
    return Paint()
      ..color = appearance.majorTickColor
      ..strokeWidth = appearance.majorTickWidth
      ..strokeCap = StrokeCap.round;
  }
  Paint get _shadowPaint {
    return Paint()
      ..color = appearance.shadowColor
      ..maskFilter = MaskFilter.blur(
        BlurStyle.normal,
        appearance.shadowBlurRadius);
  }

  void _drawMainCircle(Canvas canvas){
    canvas.drawCircle(
      layout.center,
      layout.mainRadius,
      _surfacePaint
    );
    canvas.drawCircle(
      layout.center,
      layout.mainRadius,
      _mainBorderPaint
    );
    canvas.drawCircle(
      layout.center,
      layout.innerBorderRadius,
      _innerBorderPaint
    );    
  }
  void _drawIndicator(Canvas canvas){
    canvas.drawLine(
      layout.center,
      layout.indicatorPoint,
      _indicatorPaint
    );
  }

  void _drawTicks(Canvas canvas){
    for(final tickAngle in layout.minorTickAngles) {
      canvas.drawLine(
        layout.minorTickStartPoint(tickAngle),
        layout.minorTickEndPoint(tickAngle),
        _minorTickPaint
      );
    }
    for(final tickAngle in layout.majorTickAngles) {
      canvas.drawLine(
        layout.majorTickStartPoint(tickAngle),
        layout.majorTickEndPoint(tickAngle),
        _majorTickPaint
      );
    }
  }
  void _drawInnerCircle(Canvas canvas){
    canvas.drawCircle(
      layout.center,
      layout.innerRadius,
      _shadowPaint
    );
    canvas.drawCircle(
      layout.center,
      layout.innerRadius,
      _surfacePaint
    );
  }
  void _drawBoundryLines(Canvas canvas){
    canvas.drawLine(
      layout.center,
      layout.pointAtStartAngle(),
      _boundryPaint
    );
    canvas.drawLine(
      layout.center,
      layout.pointAtEndAngle(),
      _boundryPaint
    );
  }

  @override
  void paint(Canvas canvas, _){
    _drawTicks(canvas);
    _drawBoundryLines(canvas);
    _drawMainCircle(canvas);
    _drawIndicator(canvas);
    _drawInnerCircle(canvas);
  }

  @override
  bool shouldRepaint(covariant RotaryKnobPainter oldDelegate) {
    return oldDelegate.layout != layout ||
      oldDelegate.appearance != appearance;
  }
}
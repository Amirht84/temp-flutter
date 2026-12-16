import 'package:flutter/material.dart';
import 'package:rotary_knob/rotary_knob.dart';
import 'package:rotary_knob/src/rotary_knob_layout.dart';
import 'rotary_knob_painter.dart';

class RotaryKnob extends StatefulWidget {
  const RotaryKnob({
    super.key,
    required this.value,
    required this.maxValue,
    required this.minValue,
    required this.startAngle,
    required this.sweepAngle,
    required this.onChanged,
    this.onChangedEnd,
    this.step = 1,
    this.style = const RotaryKnobStyle(),
  });

  final double value;
  final double maxValue;
  final double minValue;
  final double startAngle;
  final double sweepAngle;
  final double step;
  final RotaryKnobStyle style;
  final ValueChanged<double> onChanged;
  final ValueChanged<double>? onChangedEnd;

  @override
  State<RotaryKnob> createState() => _RotaryKnobState();
}

class _RotaryKnobState extends State<RotaryKnob> {
  late bool isPressed;
  late double lastAngle;
  late double lastValue;
  double _snap(double value){
    return 
      ((value - widget.minValue)/ widget.step)
        .round() * widget.step + widget.minValue;
  }
  @override void initState() {
    isPressed = false;
    super.initState();
  }
  @override
  Widget build(_) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final layout = RotaryKnobLayout.calculate(
          size: Size(constraints.maxWidth, constraints.maxHeight),
          value: widget.value,
          minValue: widget.minValue,
          maxValue: widget.maxValue,
          startAngleDegrees: widget.startAngle,
          sweepAngleDegrees: widget.sweepAngle,
          appearance: isPressed ? widget.style.pressed : widget.style.normal
        );



        return GestureDetector(
          onPanStart:(details) {
            lastAngle = layout.degreesByCenter(details.localPosition);
            lastValue = widget.value;
            setState(() => isPressed = true);
          },
          onPanUpdate:(details) {
            final currentAngle = layout.degreesByCenter(details.localPosition);
            final deltaAngle = currentAngle - lastAngle;
            final deltaValue = layout.angleToValue(
              deltaAngle,
              widget.maxValue - widget.minValue
            );
            if(deltaValue.abs() >= widget.step) {
              final currentValue = _snap(deltaValue + lastValue)
                .clamp(widget.minValue, widget.maxValue);
              lastAngle = currentAngle;
              if(currentValue != lastValue){
                lastValue = currentValue;
                widget.onChanged(lastValue);
              }
            }
          },
          onPanEnd: (details) {
            setState(() => isPressed = false);
            widget.onChangedEnd?.call(lastValue);
          },
          onPanCancel: () {
            setState(() => isPressed = false);
            widget.onChangedEnd?.call(lastValue);
          },

          child: CustomPaint(
            painter: RotaryKnobPainter(
              layout: layout,
              appearance: isPressed ? widget.style.pressed : widget.style.normal,
            ),
          ),
        );
      },
    );
  }
}
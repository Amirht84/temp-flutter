
import 'package:flutter/material.dart';
import 'package:robot_launcher_app/shared/widgets/texts.dart';
import 'package:rotary_knob/rotary_knob.dart';
import 'package:robot_launcher_app/shared/constants/themes.dart';

class RotaryKnobCard extends StatefulWidget {
  const RotaryKnobCard({
    super.key,
    this.value,
    required this.title,
    required this.minValue,
    required this.maxValue,
    required this.unit,
    required this.isDisabled,
    required this.onChangedEnd,
    required this.onChanged,
  });

  final String title;
  final double minValue;
  final double maxValue;
  final String unit;
  final bool isDisabled;
  final ValueChanged<double> onChanged;
  final ValueChanged<double> onChangedEnd;
  final double? value;

  @override
  State<StatefulWidget> createState() => _RotaryKnobCardState();
}

class _RotaryKnobCardState extends State<RotaryKnobCard> {
  late double value;

  @override
  void initState() {
    super.initState();
    value = widget.value ?? (widget.minValue + widget.maxValue) / 2;
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TitleText(widget.title),
          Expanded(
            child: Center(
              child: FractionallySizedBox(
                widthFactor: 0.9,
                heightFactor: 1,
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: RotaryKnob(
                          enabled: !widget.isDisabled,
                          value: value,
                          maxValue: widget.maxValue,
                          minValue: widget.minValue,
                          startAngle: -145,
                          sweepAngle: 110,
                          onChangedEnd: widget.onChangedEnd,
                          onChanged: widget.isDisabled
                              ? (_) {}
                              : (newValue) {
                                  widget.onChanged(newValue);
                                  setState(() => value = newValue);
                                },
                          style: RotaryKnobStyle(
                            normal: RotaryKnobAppearance(
                              innerCircleFactor: 0.3,
                              shadowBlurRadius: 1,
                              majorDivisions: 2,
                              minorDivisions: 10,
                              indicatorColor: widget.isDisabled
                                  ? Palet.disabled
                                  : Palet.primaryAccent,
                              boundryColor: widget.isDisabled
                                  ? Palet.disabled
                                  : Palet.primaryAccent,
                            ),
                            pressed: RotaryKnobAppearance(
                              innerCircleFactor: 0.3,
                              shadowBlurRadius: widget.isDisabled ? 1 : 10,
                              majorDivisions: 2,
                              minorDivisions: 10,
                              indicatorColor: widget.isDisabled
                                  ? Palet.disabled
                                  : Palet.primaryAccent,
                              boundryColor: widget.isDisabled
                                  ? Palet.disabled
                                  : Palet.primaryAccent,
                            ),
                          ),
                        ),
                      ),
                      Center(
                        child: IgnorePointer(
                          child: Text(
                            '${value.toStringAsFixed(0)} ${widget.unit}',
style: Theme.of(context).textTheme.headlineMedium?.copyWith(
  fontSize: (Theme.of(context).textTheme.headlineMedium?.fontSize ?? 24) / (5/3),
  fontWeight: .bold,
),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

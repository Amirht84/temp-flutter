import 'control_drag.dart';
import 'package:flutter/material.dart';
import 'package:robot_launcher_app/shared/constants/themes.dart';
import 'package:robot_launcher_app/shared/widgets/texts.dart';

enum Mode { normal, titleHorizon }

class FlexibleSlider extends StatefulWidget {
  const FlexibleSlider({
    super.key,
    required this.minValue,
    required this.maxValue,
    required this.title,
    required this.onChangedEnd,
    this.isVertical = false,
    this.isDisabled = false,
    this.unit = "",
    this.mode = .normal,
    this.value,
    this.onChanged,
  });

  final double minValue;
  final double maxValue;
  final String title;
  final bool isVertical;
  final String unit;
  final bool isDisabled;
  final ValueChanged<double> onChangedEnd;
  final Mode mode;
  final double? value;
  final ValueChanged<double>? onChanged;

  @override
  State<FlexibleSlider> createState() => _FlexibleSliderState();
}

class _FlexibleSliderState extends State<FlexibleSlider> {
  late double value;
  @override
  void initState() {
    super.initState();
    value = widget.value ?? widget.minValue;
  }

  @override
  Widget build(BuildContext context) {
    value = widget.value ?? value;
    final slider = _Slider(
      minValue: widget.minValue,
      maxValue: widget.maxValue,
      value: value,
      isVertical: widget.isVertical,
      onChanged: (newValue) {
        setState(() {
          value = newValue;
        });
        widget.onChanged?.call(value);
      },
      isDisabled: widget.isDisabled,
      onChangedEnd: widget.onChangedEnd,
      unit: widget.unit,
    );
    return Column(
      mainAxisSize: widget.isVertical ? MainAxisSize.max : MainAxisSize.min,
      children: [
        switch (widget.mode) {
          .normal => Column(
            children: [
              TitleText(widget.title),
              ValueText('${value.toInt()}${widget.unit}'),
            ],
          ),
          .titleHorizon => TitleText(
            '${widget.title}: ${value.toInt()}${widget.unit}',
          ),
        },
        widget.isVertical ? Expanded(child: slider) : slider,
      ],
    );
  }
}

class _Slider extends StatelessWidget {
  const _Slider({
    required this.minValue,
    required this.maxValue,
    required this.onChanged,
    required this.value,
    this.isDisabled = false,
    this.unit = "",
    this.isVertical = false,
    required this.onChangedEnd,
  });
  final double minValue;
  final double maxValue;
  final String unit;
  final double value;
  final ValueChanged<double> onChanged;
  final bool isVertical;
  final ValueChanged<double> onChangedEnd;
  final bool isDisabled;
  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: .center,
      child: FractionallySizedBox(
        widthFactor: isVertical ? null : Dimensions.valueControlFactor,
        heightFactor: isVertical ? Dimensions.valueControlFactor : null,

        child: Padding(
          padding: isVertical
              ? EdgeInsets.only(bottom: Dimensions.sliderPadding)
              : EdgeInsets.only(
                  top: Dimensions.sliderPadding,
                  bottom: Dimensions.sliderBoundOffset,
                  left: Dimensions.sliderPadding,
                  right: Dimensions.sliderPadding,
                ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              RotatedBox(
                quarterTurns: isVertical ? 3 : 0,
                child: _SliderInput(
                  enabled: !isDisabled && maxValue > minValue,
                  fraction: maxValue == minValue
                      ? 0
                      : (value - minValue) / (maxValue - minValue),
                  onValue: (t) =>
                      onChanged(minValue + (maxValue - minValue) * t),
                  onEnd: (t) =>
                      onChangedEnd(minValue + (maxValue - minValue) * t),
                  child: Slider(
                    onChangeEnd: isDisabled ? null : onChangedEnd,
                    padding: EdgeInsets.zero,
                    value: value,
                    min: minValue,
                    max: maxValue,
                    activeColor: isDisabled
                        ? Palet.disabled
                        : Palet.primaryAccent,
                    onChanged: isDisabled ? null : onChanged,
                  ),
                ),
              ),
              Transform.translate(
                offset: isVertical
                    ? Offset(Dimensions.sliderBoundOffset, 0)
                    : Offset(0, Dimensions.sliderBoundOffset),
                child: Flex(
                  verticalDirection: VerticalDirection.up,
                  direction: isVertical ? Axis.vertical : Axis.horizontal,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${minValue.toInt()}$unit'),
                    Text('${maxValue.toInt()}$unit'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Inside RotatedBox both slider orientations use local horizontal coordinates.
class _SliderInput extends StatefulWidget {
  const _SliderInput({
    required this.enabled,
    required this.fraction,
    required this.onValue,
    required this.onEnd,
    required this.child,
  });
  final bool enabled;
  final double fraction;
  final ValueChanged<double> onValue;
  final ValueChanged<double> onEnd;
  final Widget child;

  @override
  State<_SliderInput> createState() => _SliderInputState();
}

class _SliderInputState extends State<_SliderInput> {
  double? _last;
  bool get _rtl => Directionality.of(context) == TextDirection.rtl;

  void _update(Offset point) {
    if (!widget.enabled) return;
    final x = (point.dx / context.size!.width).clamp(0.0, 1.0);
    final t = _rtl ? 1 - x : x;
    if (_last == t) return;
    _last = t;
    widget.onValue(t);
  }

  @override
  Widget build(BuildContext context) {
    // Keep the native slider for painting, keyboard and accessibility.
    return Stack(
      alignment: Alignment.center,
      children: [
        widget.child,
        Positioned.fill(
          child: ControlDrag(
            contains: (size, point) {
              if (!widget.enabled) return false;
              final x =
                  size.width * (_rtl ? 1 - widget.fraction : widget.fraction);
              final dy = point.dy - size.height / 2;
              return dy.abs() <= 8 || Offset(point.dx - x, dy).distance <= 14;
            },
            onStart: (details) => _update(details.localPosition),
            onUpdate: (details) => _update(details.localPosition),
            onEnd: () {
              final t = _last;
              _last = null;
              if (widget.enabled && t != null) widget.onEnd(t);
            },
            onCancel: () => _last = null,
            child: const SizedBox.expand(),
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:robot_launcher_app/features/play/manual_view_model.dart';
import 'package:robot_launcher_app/features/play/scenario_builder_view_model.dart';
import 'package:robot_launcher_app/shared/constants/dictie.dart';
import 'package:robot_launcher_app/shared/widgets/card.dart';
import 'package:robot_launcher_app/shared/widgets/rotary_knob.dart';

class RotaryCard extends StatefulWidget {
  const RotaryCard({
    super.key,
    required this.manualViewModel,
    this.isDisabled = false,
    required this.builderViewModel,
  });
  final ManualViewModel manualViewModel;
  final bool isDisabled;
  final ScenarioBuilderViewModel builderViewModel;
  @override
  State<StatefulWidget> createState() => _RotaryCardState();
}

class _RotaryCardState extends State<RotaryCard> {
  void _onValueChanged(double val){
    widget.builderViewModel.editManualShot(horizontalDegree: val);
    widget.manualViewModel.setHorizonAngle(val);
  }
  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: RotaryKnobCard(
              title: "Horizontal Degree",
              minValue: -90,
              maxValue: 90,
              unit: Units.degree,
              isDisabled: widget.isDisabled,
              onChanged: _onValueChanged,
              onChangedEnd:(value) {},
            ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:robot_launcher_app/features/play/manual_view_model.dart';
import 'package:robot_launcher_app/features/play/scenario_builder_view_model.dart';
import 'package:robot_launcher_app/shared/widgets/card.dart';
import 'package:robot_launcher_app/shared/widgets/sliders.dart';
import 'package:robot_launcher_app/shared/constants/dictie.dart';
import 'package:robot_launcher_app/shared/widgets/dividers.dart';
import 'package:robot_launcher_app/features/play/scenario_model.dart';


class MotorsCard extends StatefulWidget {
  const MotorsCard({
    super.key,
    required this.isDisabled,
    required this.manualViewModel,
    required this.builderViewModel,
  });

  final bool isDisabled;
  final ManualViewModel manualViewModel;
  final ScenarioBuilderViewModel builderViewModel;

  @override
  State<StatefulWidget> createState() => _MotorsCardState();
}

class _MotorsCardState extends State<MotorsCard> {
  late double _upWheelSpeed;
  late double _downWheelSpeed;

  ManualShot get _shot {
    return widget.builderViewModel.shot as ManualShot;
  }

  @override
  void initState() {
    super.initState();
    _upWheelSpeed = _shot.upWheelSpeed;
    _downWheelSpeed = _shot.downWheelSpeed;
    widget.builderViewModel.addListener(_onViewModelChanged);
  }

  @override
  void dispose() {
    widget.builderViewModel.removeListener(_onViewModelChanged);
    super.dispose();
  }

  void _onViewModelChanged() {
    _downWheelSpeed = _shot.downWheelSpeed;
    _upWheelSpeed = _shot.upWheelSpeed;
  }

  void _onUpMotorChanged(double val){
    _upWheelSpeed = val;
    widget.builderViewModel.editManualShot(upWheelSpeed: val);
    widget.manualViewModel.setUpMotor(val.toInt());
  }
  void _onDownMotorChanged(double val){
    _downWheelSpeed = val;
    widget.builderViewModel.editManualShot(downWheelSpeed: val);
    widget.manualViewModel.setDownMotor(val.toInt());
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FlexibleSlider(
            value: _upWheelSpeed,
            minValue: 0,
            maxValue: 100,
            title: 'Up Wheel Speed',
            unit: Units.percent,
            isDisabled: widget.isDisabled,
            onChanged: (newValue) => setState(() => _upWheelSpeed = newValue),
            onChangedEnd: _onUpMotorChanged,
          ),
          HorizonDivider(),
          FlexibleSlider(
            value: _downWheelSpeed,
            minValue: 0,
            maxValue: 100,
            title: 'Down Wheel Speed',
            unit: Units.percent,
            isDisabled: widget.isDisabled,
            onChanged: (newValue) => setState(() => _downWheelSpeed = newValue),
            onChangedEnd: _onDownMotorChanged,
          ),
        ],
      ),
    );
  }
}

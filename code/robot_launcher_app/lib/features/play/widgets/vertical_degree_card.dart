import 'package:flutter/material.dart';
import 'package:robot_launcher_app/features/play/manual_view_model.dart';
import 'package:robot_launcher_app/features/play/scenario_builder_view_model.dart';
import 'package:robot_launcher_app/shared/constants/dictie.dart';
import 'package:robot_launcher_app/shared/widgets/card.dart';
import 'package:robot_launcher_app/shared/widgets/sliders.dart';
import 'package:robot_launcher_app/features/play/scenario_model.dart';


class VerticalDegreeCard extends StatefulWidget {
  const VerticalDegreeCard({
    super.key,
    required this.manualViewModel,
    this.isDisabled = false,
    required this.builderViewModel,
  });

  final ScenarioBuilderViewModel builderViewModel;
  final ManualViewModel manualViewModel;
  final bool isDisabled;

  @override
  State<StatefulWidget> createState() => _VerticalDegreeCardState();
}

class _VerticalDegreeCardState extends State<VerticalDegreeCard> {
  late double _value;

  ManualShot get _shot {
    return widget.builderViewModel.shot as ManualShot;
  }

  @override
  void initState() {
    super.initState();
    _value = _shot.verticalDegree;
    widget.builderViewModel.addListener(_onViewModelChanged);
  }

  
  @override
  void dispose() {
    widget.builderViewModel.removeListener(_onViewModelChanged);
    super.dispose();
  }


  void _onViewModelChanged() {
    _value = _shot.verticalDegree;
  }
  void _onValueChangedEnd(double val){
    _value = val;
    widget.manualViewModel.setVerticAngle(val);
    widget.builderViewModel.editManualShot(verticalDegree: val);
  }
  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: FlexibleSlider(
        value: _value,
        minValue: 20,
        maxValue: 75,
        title: "Vertical Degree",
        isVertical: true,
        onChangedEnd: _onValueChangedEnd,
        onChanged: (newValue) => setState(() => _value = newValue),
        isDisabled: widget.isDisabled,
        unit: Units.degree,
      ),
    );
  }
}

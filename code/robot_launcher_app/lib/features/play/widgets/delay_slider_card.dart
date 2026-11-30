import 'package:flutter/material.dart';
import 'package:robot_launcher_app/features/play/scenario_builder_view_model.dart';
import 'package:robot_launcher_app/shared/widgets/card.dart';
import 'package:robot_launcher_app/shared/widgets/sliders.dart';

class DelaySliderCard extends StatefulWidget {
  const DelaySliderCard({super.key, required this.viewModel});
  final ScenarioBuilderViewModel viewModel;

  @override
  State<StatefulWidget> createState() => _DelaySliderCardState();
}

class _DelaySliderCardState extends State<DelaySliderCard> {
  late double _value;

  @override
  void initState() {
    super.initState();
    _value = widget.viewModel.shot.delay;
    widget.viewModel.addListener(_onViewModelChanged);
  }

  void _onViewModelChanged() {
    _value = widget.viewModel.shot.delay;
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(_onViewModelChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          Expanded(
            child: FlexibleSlider(
              value: _value,
              minValue: 2,
              maxValue: 10,
              title: 'Delay',
              onChangedEnd: (delay) {
                _value = delay;
                widget.viewModel.editShot(delay);
              },
              mode: .titleHorizon,
              unit: 's',
              onChanged: (newValue) => setState(() => _value = newValue),
            ),
          ),
        ],
      ),
    );
  }
}

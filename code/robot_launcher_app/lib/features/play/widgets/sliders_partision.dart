import 'package:flutter/material.dart';
import 'package:robot_launcher_app/features/play/manual_view_model.dart';
import 'package:robot_launcher_app/features/play/scenario_builder_view_model.dart';
import 'package:robot_launcher_app/features/play/widgets/motors_card.dart';
import 'package:robot_launcher_app/features/play/widgets/vertical_degree_card.dart';
import 'package:robot_launcher_app/shared/widgets/dividers.dart';

class SlidersPartison extends StatelessWidget {
  const SlidersPartison({
    super.key,
    required this.manualViewModel,
    required this.isDisabled,
    required this.builderViewModel,
  });

  final ManualViewModel manualViewModel;
  final bool isDisabled;
  final ScenarioBuilderViewModel builderViewModel;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 2,
            child: MotorsCard(
              isDisabled: isDisabled,
              manualViewModel: manualViewModel,
              builderViewModel: builderViewModel,
            ),
          ),
          EmptyDivider(isVertical: true),
          Expanded(
            flex: 1,
            child: VerticalDegreeCard(
              manualViewModel: manualViewModel,
              isDisabled: isDisabled,
              builderViewModel: builderViewModel
            ),
          ),
        ],
      ),
    );
  }
}

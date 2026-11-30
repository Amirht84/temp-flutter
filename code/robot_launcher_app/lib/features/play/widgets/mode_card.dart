import 'package:flutter/material.dart';
import 'package:robot_launcher_app/features/play/scenario_builder_view_model.dart';
import 'package:robot_launcher_app/shared/widgets/buttons.dart';
import 'package:robot_launcher_app/shared/widgets/card.dart';
import 'package:robot_launcher_app/shared/widgets/dividers.dart';
import 'package:robot_launcher_app/shared/widgets/texts.dart';

class ModeCard extends StatefulWidget {
  const ModeCard({super.key, required this.viewModel});
  final ScenarioBuilderViewModel viewModel;

  @override
  State<StatefulWidget> createState() => _ModeCardState();
}

class _ModeCardState extends State<ModeCard> {
  int get _index {
    return widget.viewModel.shot is AutoShot ? 0 : 1;
  }

  void _onToggle(int index) {
    if (_index == index) return;
    setState(() {
      if (index == 0) {
        widget.viewModel.convertCurrentShotToAuto();
      } else {
        widget.viewModel.convertCurrentShotToManual();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
          child: SelectionMother(
            selectedIndex: _index,
            onToggle: _onToggle,
            children: [
              SelectionOption(text: 'Auto Shot'),
              SelectionOption(text: 'Manual Shot'),
            ],
          ),

    );
  }
}

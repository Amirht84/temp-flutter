import 'package:flutter/material.dart';
import 'package:robot_launcher_app/features/play/scenario_builder_view_model.dart';
import 'package:robot_launcher_app/shared/constants/assets.dart';
import 'package:robot_launcher_app/shared/widgets/buttons.dart';
import 'package:robot_launcher_app/shared/widgets/card.dart';
import 'package:robot_launcher_app/shared/widgets/dividers.dart';
import 'package:robot_launcher_app/shared/widgets/texts.dart';

enum SpinType {
  flat(0),
  topSpin(1),
  slice(2),
  kick(3);

  @override
  String toString() {
    return switch (this) {
      .flat => 'Flat',
      .topSpin => 'TopSpin',
      .slice => 'Slice',
      .kick => 'Kick',
    };
  }

  final int value;
  const SpinType(this.value);
}

class SpinCard extends StatefulWidget {
  const SpinCard({super.key, this.isDisabled = false, required this.viewModel});
  final bool isDisabled;
  final ScenarioBuilderViewModel viewModel;
  @override
  State<StatefulWidget> createState() => _SpinCardState();
}

class _SpinCardState extends State<SpinCard> {
  AutoShot get _shot => widget.viewModel.shot as AutoShot;
  void _onToggle(int index) {
    setState(() {
      if (_shot.spin.value != index) {
        widget.viewModel.editAutoShot(spin: SpinType.values[index]);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        children: [
          TitleText("Spin"),
          EmptyDivider(),
          SelectionMother(
            selectedIndex: _shot.spin.value,
            onToggle: _onToggle,
            children: [
              SelectionOption(text: "Flat", iconPath: AppAssets.flat),
              SelectionOption(text: "TopSpin", iconPath: AppAssets.topSpin),
              SelectionOption(text: "Slice", iconPath: AppAssets.slice),
              SelectionOption(text: "Kick", iconPath: AppAssets.kick),
            ],
          ),
        ],
      ),
    );
  }
}

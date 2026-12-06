
import 'package:flutter/material.dart';
import 'package:robot_launcher_app/features/play/scenario_builder_view_model.dart';
import 'package:robot_launcher_app/features/play/scenario_model.dart';
import 'package:robot_launcher_app/shared/constants/assets.dart';
import 'package:robot_launcher_app/shared/widgets/buttons.dart';
import 'package:robot_launcher_app/shared/widgets/card.dart';
import 'package:robot_launcher_app/shared/widgets/dividers.dart';
import 'package:robot_launcher_app/shared/widgets/texts.dart';

class SpinCard extends StatefulWidget {
  const SpinCard({
    super.key,
    this.isDisabled = false,
    this.viewModel,
  });

  final bool isDisabled;
  final ScenarioBuilderViewModel? viewModel;

  @override
  State<SpinCard> createState() => _SpinCardState();
}

class _SpinCardState extends State<SpinCard> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = _getInitialIndex();
  }

  int _getInitialIndex() {
    final shot = widget.viewModel?.shot;

    return shot is AutoShot ? shot.spin.value : 0;
  }

  @override
  void didUpdateWidget(covariant SpinCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.viewModel != widget.viewModel &&
        widget.viewModel != null) {
      _selectedIndex = _getInitialIndex();
    }
  }

  void _onToggle(int index) {
    if (widget.isDisabled) return;

    setState(() {
      _selectedIndex = index;
    });

    final viewModel = widget.viewModel;

    if (viewModel?.shot is AutoShot) {
      viewModel!.editAutoShot(
        spin: SpinType.values[index],
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        children: [
          TitleText("Spin"),
          EmptyDivider(),
          SelectionMother(
            selectedIndex: _selectedIndex,
            onToggle: _onToggle,
            isDisabled: widget.isDisabled,
            children: [
              SelectionOption(text: "Flat", iconPath: AppAssets.flat),
              SelectionOption(text: "TopSpin", iconPath: AppAssets.topSpin),
              // SelectionOption(text: "Slice", iconPath: AppAssets.slice),
              // SelectionOption(text: "Kick", iconPath: AppAssets.kick),
            ],
          ),
        ],
      ),
    );
  }
}

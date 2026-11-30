import 'package:flutter/material.dart';
import 'package:robot_launcher_app/features/play/scenario_builder_view_model.dart';
import 'package:robot_launcher_app/shared/constants/themes.dart';
import 'package:robot_launcher_app/shared/widgets/buttons.dart';
import 'package:robot_launcher_app/shared/widgets/texts.dart';
import 'package:robot_launcher_app/features/play/scenario_model.dart';

class TimeLineListView extends StatelessWidget {
  const TimeLineListView({
    super.key,
    required this.viewModel,
    required this.onShotSelected,
  });

  final ScenarioBuilderViewModel viewModel;
  final ValueChanged<int> onShotSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TitleText('Time Line'),
        SizedBox(
          height: 60,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: viewModel.shotsCount,
            itemBuilder: (context, index) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TimeLineEntry(
                    shot: viewModel.shots[index],
                    isSelected: index == viewModel.shotIndex,
                    index: index,
                    onSelect: () => onShotSelected(index),
                  ),
                  if (index == viewModel.shotsCount - 1)
                    WhiteBobble(
                      firstDesc: 'New',
                      secondDesc: '+',
                      onPressed: () {
                        viewModel.addNewShotToEnd();
                        onShotSelected(viewModel.shotIndex);
                      },
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class TimeLineEntry extends StatelessWidget {
  const TimeLineEntry({
    super.key,
    required this.shot,
    required this.index,
    required this.isSelected,
    required this.onSelect,
  });

  final ScenarioShot shot;
  final int index;
  final bool isSelected;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    final firstDesc = switch (shot) {
      AutoShot autoShot => 'Zone ${autoShot.zone}',
      ManualShot() => 'Manual',
    };

    final secondDesc = switch (shot) {
      AutoShot autoShot => '${autoShot.spin}',
      ManualShot() => '#$index',
    };

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        isSelected
            ? GreenBobble(
                firstDesc: firstDesc,
                secondDesc: secondDesc,
                onPressed: onSelect,
              )
            : WhiteBobble(
                firstDesc: firstDesc,
                secondDesc: secondDesc,
                onPressed: onSelect,
              ),
        _TimeDiff(shot.delay.toInt()),
      ],
    );
  }
}

class _TimeDiff extends StatelessWidget {
  const _TimeDiff(this.time);

  final int time;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 40,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Divider(),
          Text('${time}s', style: TextStyle(color: Palet.secondaryText)),
        ],
      ),
    );
  }
}

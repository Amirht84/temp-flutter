import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:robot_launcher_app/features/app_shell/mode_view_model.dart';
import 'package:robot_launcher_app/features/play/pages/idle_page.dart';
import 'package:robot_launcher_app/features/play/pages/scenario_builder_page.dart';
import 'package:robot_launcher_app/features/play/manual_view_model.dart';
class PlayPage extends StatefulWidget {
  const PlayPage({
    super.key,
    required this.modeViewModel,
    this.isDisabled = false,
    required this.repo
  });

  final ModeViewModel modeViewModel;
  final bool isDisabled;
  final BleRepository repo;
  @override
  State<StatefulWidget> createState() => _PlayPageState();
}

class _PlayPageState extends State<PlayPage> {
  late ManualViewModel _manualViewModel;
  @override
  void initState() {
    super.initState();
    _manualViewModel = ManualViewModel(widget.repo);
  }  
  @override
  Widget build(BuildContext context) {
    return IdlePage(
      modeViewModel: widget.modeViewModel,
      isDisabled: widget.isDisabled,
      onNewPressed: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) =>
              ScenarioBuilderPage(modeViewModel: widget.modeViewModel, manualViewModel: _manualViewModel, isDisabled: widget.isDisabled,),
        ),
      ),
    );
  }
}

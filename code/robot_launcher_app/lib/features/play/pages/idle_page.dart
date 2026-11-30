import 'package:flutter/material.dart';
import 'package:robot_launcher_app/features/app_shell/mode_view_model.dart';
import 'package:robot_launcher_app/features/play/play_view_model.dart';
import 'package:robot_launcher_app/features/play/scenario_builder_view_model.dart';
import 'package:robot_launcher_app/features/play/widgets/scenarios_list_view.dart';
import 'package:robot_launcher_app/features/play/widgets/spin_card.dart';
import 'package:robot_launcher_app/features/play/widgets/tennis_court_card.dart';
import 'package:robot_launcher_app/shared/constants/assets.dart';
import 'package:robot_launcher_app/shared/constants/themes.dart';
import 'package:robot_launcher_app/shared/widgets/buttons.dart';
import 'package:robot_launcher_app/shared/widgets/dividers.dart';
import 'package:robot_launcher_app/shared/widgets/tab.dart';

class IdlePage extends StatefulWidget {
  const IdlePage({
    super.key,
    this.isDisabled = false,
    required this.modeViewModel,
    required this.onNewPressed,
  });
  final bool isDisabled;
  final ModeViewModel modeViewModel;
  final VoidCallback onNewPressed;
  @override
  State<StatefulWidget> createState() => _IdlePageState();
}

class _IdlePageState extends State<IdlePage> {
  late Position? _selectedTab;
  void _onTabPressed(Position position) {
    setState(() {
      if (_selectedTab == position) {
        _selectedTab = null;
      } else {
        _selectedTab = position;
      }
    });
  }

  late ScenarioBuilderViewModel _scenarioViewModel;

  @override
  void initState() {
    _scenarioViewModel = ScenarioBuilderViewModel();
    _scenarioViewModel.addListener(() => setState(() {}));
    _selectedTab = null;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final isDisabled = widget.isDisabled || widget.modeViewModel.isStopped;
    final stopButton = widget.modeViewModel.isStopped
        ? GreenButton(
            iconPath: AppAssets.start,
            onPressed: () => setState(widget.modeViewModel.switchStop),
            text: 'Start',
            isDisabled: widget.isDisabled,
          )
        : RedButton(
            text: 'Stop',
            onPressed: () => setState(widget.modeViewModel.switchStop),
            iconPath: AppAssets.stop,
            isDisabled: widget.isDisabled,
          );
    return PopScope(
      canPop: _selectedTab == null,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _selectedTab != null) {
          setState(() => _selectedTab = null);
        }
      },
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: Dimensions.bodyPadding),
          child: Column(
            children: [
              SizedBox(
                height: 400,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Align(
                      alignment: .center,
                      child: SizedBox(
                        width: 300,
                        child: TennisCourtCard(
                          isDisabled: isDisabled,
                          viewModel: _scenarioViewModel,
                        ),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      top: 0,
                      bottom: 0,
                      child: AppTab(
                        position: .left,
                        isSelected: _selectedTab == .left,
                        icon: Icons.smart_toy_sharp,
                        onPressed: () => _onTabPressed(.left),
                        child: Column(
                          children: [
                            Text(
                              'Play With AI',
                              style: TextStyle(fontWeight: .bold, fontSize: 20),
                            ),
                            HorizonDivider(),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: .spaceBetween,
                                children: [
                                  RedButton(text: 'Hard', onPressed: () {}),
                                  WhiteButton(text: 'Medium', onPressed: () {}),
                                  GreenButton(text: 'Easy', onPressed: () {}),
                                ],
                              ),
                            ),
                            HorizonDivider(),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      right: 0,
                      top: 0,
                      bottom: 0,
                      child: AppTab(
                        position: .right,
                        isSelected: _selectedTab == .right,
                        onPressed: () => _onTabPressed(.right),
                        icon: Icons.account_tree,
                        child: ScenariosListView(
                          scenarios: scenarios,
                          onNewPressed: widget.onNewPressed,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              EmptyDivider(),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: Dimensions.bodyPadding,
                ),
                child: Column(
                  children: [
                    SpinCard(
                      isDisabled: isDisabled,
                      viewModel: _scenarioViewModel,
                    ),
                    EmptyDivider(),
                    GreenButton(
                      isDisabled: isDisabled,
                      iconPath: AppAssets.tennisBall,
                      text: "Launch!",
                      onPressed: () {
                        /* to be implemented */
                      },
                    ),
                    stopButton,
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

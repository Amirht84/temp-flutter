import 'package:flutter/material.dart';
import 'package:robot_launcher_app/features/app_shell/mode_view_model.dart';
import 'package:robot_launcher_app/features/play/scenario_builder_view_model.dart';
import 'package:robot_launcher_app/features/play/widgets/delay_slider_card.dart';
import 'package:robot_launcher_app/features/play/widgets/spin_card.dart';
import 'package:robot_launcher_app/features/play/widgets/tennis_court_card.dart';
import 'package:robot_launcher_app/features/play/widgets/text_field_card.dart';
import 'package:robot_launcher_app/features/play/widgets/time_line_list_view.dart';
import 'package:robot_launcher_app/shared/constants/assets.dart';
import 'package:robot_launcher_app/shared/constants/themes.dart';
import 'package:robot_launcher_app/shared/widgets/buttons.dart';
import 'package:robot_launcher_app/shared/widgets/card.dart';
import 'package:robot_launcher_app/shared/widgets/dividers.dart';
import 'package:robot_launcher_app/shared/widgets/tab.dart';

const double buttonWidth = 150;

class ScenarioBuilderPage extends StatefulWidget {
  const ScenarioBuilderPage({
    super.key,
    required this.modeViewModel,
  });

  final ModeViewModel modeViewModel;

  @override
  State<ScenarioBuilderPage> createState() =>
      _ScenarioBuilderPageState();
}

class _ScenarioBuilderPageState extends State<ScenarioBuilderPage> {
  late final ScenarioBuilderViewModel _scenarioBuilderViewModel;
  Position? _selectedTab;

  @override
  void initState() {
    super.initState();
    _scenarioBuilderViewModel = ScenarioBuilderViewModel();
  }

  @override
  void dispose() {
    _scenarioBuilderViewModel.dispose();
    super.dispose();
  }

  void _onTabPressed(Position position) {
    setState(() {
      _selectedTab = _selectedTab == position ? null : position;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _scenarioBuilderViewModel,
      builder: (context, child) {
        return Scaffold(
          resizeToAvoidBottomInset: false,
          appBar: AppBar(
            backgroundColor: Palet.secondBackground,
            title: const Text('Scenario Builder'),
            centerTitle: true,
          ),
          body: PopScope(
            canPop: _selectedTab == null,
            onPopInvokedWithResult: (didPop, result) {
              if (!didPop && _selectedTab != null) {
                setState(() => _selectedTab = null);
              }
            },
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.only(
                  top: Dimensions.bodyPadding,
                  bottom: 55,
                ),
                child: Column(
                  children: [
                    SizedBox(
                      height: 400,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Align(
                            alignment: Alignment.center,
                            child: SizedBox(
                              width: 300,
                              child: TennisCourtCard(
                                viewModel: _scenarioBuilderViewModel,
                              ),
                            ),
                          ),
                          Positioned(
                            right: 0,
                            top: 0,
                            bottom: 0,
                            child: AppTab(
                              position: Position.right,
                              isSelected:
                                  _selectedTab == Position.right,
                              icon: Icons.build,
                              onPressed: () =>
                                  _onTabPressed(Position.right),
                              child: Padding( 
                                padding: EdgeInsetsGeometry.symmetric(vertical: 30),
                                child: Column(
                                children: [
                                  
                                  WhiteButton(
                                  text: 'Manual Shot',
                                  onPressed: () {},
                                ),
                                Expanded(child: Center( child:Text('more gadgets will be here'),))
                                ]
                              ),)
                            ),
                          ),
                          Positioned(
                            left: 0,
                            top: 0,
                            bottom: 0,
                            child: AppTab(
                              position: Position.left,
                              isSelected:
                                  _selectedTab == Position.left,
                              icon: Icons.file_copy,
                              onPressed: () =>
                                  _onTabPressed(Position.left),
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceAround,
                                children: [
                                  TextFieldCard(),
                                  WhiteButton(
                                    text: 'Draft',
                                    onPressed: () {},
                                  ),
                                  GreenButton(
                                    text: 'Save',
                                    onPressed: () {},
                                  ),
                                  RedButton(
                                    text: 'Delete',
                                    onPressed: () {},
                                  ),
                                ],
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
                            viewModel: _scenarioBuilderViewModel,
                          ),
                          EmptyDivider(),
                          DelaySliderCard(
                            viewModel: _scenarioBuilderViewModel,
                          ),
                          EmptyDivider(),
                          AppCard(
                            child: SizedBox(
                              height: 160,
                              child: Column(
                                children: [
                                  Expanded(
                                    child: TimeLineListView(
                                      viewModel:
                                          _scenarioBuilderViewModel,
                                    ),
                                  ),
                                  HorizonDivider(hasPadding: false),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      SizedBox(
                                        width: buttonWidth,
                                        child: RedButton(
                                          text: 'Delete Shot',
                                          onPressed:
                                              _scenarioBuilderViewModel
                                                  .deleteShot,
                                        ),
                                      ),
                                      SizedBox(
                                        width: buttonWidth,
                                        child: GreenButton(
                                          text: 'New Shot',
                                          onPressed:
                                              _scenarioBuilderViewModel
                                                  .addNewShot,
                                          iconPath: AppAssets.newCross,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
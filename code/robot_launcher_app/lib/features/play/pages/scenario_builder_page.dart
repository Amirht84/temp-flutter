import 'package:flutter/material.dart';
import 'package:robot_launcher_app/features/app_shell/mode_view_model.dart';
import 'package:robot_launcher_app/features/play/scenario_builder_view_model.dart';
import 'package:robot_launcher_app/features/play/widgets/bottom_navigation_bar_scenario.dart';
import 'package:robot_launcher_app/features/play/widgets/delay_slider_card.dart';
import 'package:robot_launcher_app/features/play/widgets/mode_card.dart';
import 'package:robot_launcher_app/features/play/widgets/motors_card.dart';
import 'package:robot_launcher_app/features/play/widgets/rotary_card.dart';
import 'package:robot_launcher_app/features/play/widgets/sliders_partision.dart';
import 'package:robot_launcher_app/features/play/widgets/spin_card.dart';
import 'package:robot_launcher_app/features/play/widgets/tennis_court_card.dart';
import 'package:robot_launcher_app/features/play/widgets/text_field_card.dart';
import 'package:robot_launcher_app/features/play/widgets/time_line_list_view.dart';
import 'package:robot_launcher_app/features/play/widgets/vertical_degree_card.dart';
import 'package:robot_launcher_app/shared/constants/assets.dart';
import 'package:robot_launcher_app/shared/constants/themes.dart';
import 'package:robot_launcher_app/shared/widgets/buttons.dart';
import 'package:robot_launcher_app/shared/widgets/card.dart';
import 'package:robot_launcher_app/shared/widgets/dividers.dart';
import 'package:robot_launcher_app/shared/widgets/tab.dart';
import 'package:robot_launcher_app/features/play/manual_view_model.dart';

// -----------------------------------------------------------------------------
// Dimensions & Constants
// -----------------------------------------------------------------------------

const double scenarioPageBottomPadding = 55;
const double scenarioPageTopPadding = Dimensions.bodyPadding;

const double autoPanelHeight = 400;
const double tennisCourtWidth = 300;

const double manualPanelHeight = 600;
const double manualContentHorizontalPadding = 55;

const double wheelSpeedCardSpacing = 12;
const double wheelSpeedSliderHeight = 112;
const int wheelSpeedFlex = 3;

const double degreeCardSpacing = 10;
const int degreeFlex = 3;
const int horizontalDegreeFlex = 2;
const int verticalDegreeFlex = 1;

const double tabContentVerticalPadding = 30;

const double timelineCardHeight = 160;
const double buttonWidth = 150;

// -----------------------------------------------------------------------------
// Scenario Builder Page
// -----------------------------------------------------------------------------

class ScenarioBuilderPage extends StatefulWidget {
  const ScenarioBuilderPage({super.key, required this.modeViewModel, required this.manualViewModel,required this.isDisabled });

  final ModeViewModel modeViewModel;
  final ManualViewModel manualViewModel;
  final bool isDisabled;
  @override
  State<ScenarioBuilderPage> createState() => _ScenarioBuilderPageState();
}

class _ScenarioBuilderPageState extends State<ScenarioBuilderPage> {
  late final ScenarioBuilderViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = ScenarioBuilderViewModel();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  // Convert the current shot to the requested type.
  void _switchToAuto() {
    _viewModel.convertCurrentShotToAuto();
  }

  void _switchToManual() {
    _viewModel.convertCurrentShotToManual();
  }

  // Select a timeline item.
  void _selectShot(int index) {
    _viewModel.changeIndex(index);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, child) {
        final isAutoShot = _viewModel.shot is AutoShot;

        return Scaffold(
          resizeToAvoidBottomInset: false,
          appBar: AppBar(
            backgroundColor: Palet.secondBackground,
            title: Text('Scenario Builder'),
            centerTitle: true,
          ),
          body: SingleChildScrollView(
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsetsGeometry.only(top: Dimensions.bodyPadding, left: Dimensions.bodyPadding, right: Dimensions.bodyPadding),
                  child: ModeCard(viewModel: _viewModel),
                ),

                // Current Page: determined by the current shot type.
                if (isAutoShot)
                  AutoPage(
                    key: const ValueKey('auto'),
                    viewModel: _viewModel,
                    onManualPressed: _switchToManual,
                  )
                else
                  ManualPage(
                    key: const ValueKey('manual'),
                    viewModel: _viewModel,
                    onAutoPressed: _switchToAuto,
                    manualViewModel: widget.manualViewModel,
                  ),

                EmptyDivider(),

                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: Dimensions.bodyPadding,
                  ),
                  child: Column(
                    children: [
                                  GreenButton(
              isDisabled: widget.isDisabled,
              iconPath: AppAssets.tennisBall,
              text: "Launch!",
              onPressed: () => widget.manualViewModel.launch(),
            ),
            EmptyDivider(),

                      
                      DelaySliderCard(viewModel: _viewModel),

                      EmptyDivider(),

                      AppCard(
                        child: SizedBox(
                          height: timelineCardHeight,
                          child: Column(
                            children: [
                              Expanded(
                                child: TimeLineListView(
                                  viewModel: _viewModel,
                                  onShotSelected: _selectShot,
                                ),
                              ),

                              HorizonDivider(hasPadding: false),

                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    width: buttonWidth,
                                    child: RedButton(
                                      text: 'Delete Shot',
                                      onPressed: _viewModel.deleteShot,
                                    ),
                                  ),
                                  SizedBox(
                                    width: buttonWidth,
                                    child: GreenButton(
                                      text: 'New Shot',
                                      onPressed: _viewModel.addNewShot,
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

                const SizedBox(height: scenarioPageBottomPadding),
              ],
            ),
          ),
          bottomNavigationBar: BottomScenarioButton(onPressed: (){}),
        );
      },
    );
  }
}

// -----------------------------------------------------------------------------
// Auto Page
// -----------------------------------------------------------------------------

class AutoPage extends StatefulWidget {
  const AutoPage({
    super.key,
    required this.viewModel,
    required this.onManualPressed,
  });

  final ScenarioBuilderViewModel viewModel;
  final VoidCallback onManualPressed;

  @override
  State<AutoPage> createState() => _AutoPageState();
}

class _AutoPageState extends State<AutoPage> {
  Position? _selectedTab;

  void _onTabPressed(Position position) {
    setState(() {
      _selectedTab = _selectedTab == position ? null : position;
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _selectedTab == null,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _selectedTab != null) {
          setState(() => _selectedTab = null);
        }
      },
      child: Padding(
        padding: const EdgeInsets.only(top: scenarioPageTopPadding),
        child: Column(
          children: [
            SizedBox(
              height: autoPanelHeight,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Align(
                    alignment: Alignment.center,
                    child: SizedBox(
                      width: tennisCourtWidth,
                      child: TennisCourtCard(viewModel: widget.viewModel),
                    ),
                  ),

                  // Positioned(
                  //   right: 0,
                  //   top: 0,
                  //   bottom: 0,
                  //   child: AppTab(
                  //     position: Position.right,
                  //     isSelected: _selectedTab == Position.right,
                  //     icon: Icons.build,
                  //     onPressed: () => _onTabPressed(Position.right),
                  //     child: Padding(
                  //       padding: const EdgeInsets.symmetric(
                  //         vertical: tabContentVerticalPadding,
                  //       ),
                  //       child: Column(
                  //         children: [
                  //           WhiteButton(
                  //             text: 'Manual Shot',
                  //             onPressed: widget.onManualPressed,
                  //           ),
                  //           const Expanded(
                  //             child: Center(
                  //               child: Text('more gadgets will be here'),
                  //             ),
                  //           ),
                  //         ],
                  //       ),
                  //     ),
                  //   ),
                  // ),

                  // Positioned(
                  //   left: 0,
                  //   top: 0,
                  //   bottom: 0,
                  //   child: AppTab(
                  //     position: Position.left,
                  //     isSelected: _selectedTab == Position.left,
                  //     icon: Icons.file_copy,
                  //     onPressed: () => _onTabPressed(Position.left),
                  //     child: Column(
                  //       mainAxisAlignment: MainAxisAlignment.spaceAround,
                  //       children: [
                  //         TextFieldCard(),
                  //         WhiteButton(text: 'Draft', onPressed: () {}),
                  //         GreenButton(text: 'Save', onPressed: () {}),
                  //         RedButton(text: 'Delete', onPressed: () {}),
                  //       ],
                  //     ),
                  //   ),
                  // ),
                ],
              ),
            ),

            EmptyDivider(),

            Padding(
              padding: EdgeInsets.symmetric(horizontal: Dimensions.bodyPadding),
              child: SpinCard(viewModel: widget.viewModel),
            ),
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Manual Page
// -----------------------------------------------------------------------------

class ManualPage extends StatefulWidget {
  const ManualPage({
    super.key,
    required this.viewModel,
    required this.onAutoPressed,
    required this.manualViewModel,
  });

  final ScenarioBuilderViewModel viewModel;
  final VoidCallback onAutoPressed;
  final ManualViewModel manualViewModel;

  @override
  State<ManualPage> createState() => _ManualPageState();
}

class _ManualPageState extends State<ManualPage> {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 500,
      padding: EdgeInsetsGeometry.only(left: Dimensions.bodyPadding, right: Dimensions.bodyPadding, top: Dimensions.bodyPadding),
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: Column(
              children: [
                Expanded(
                  flex: 3,
                  child: MotorsCard(isDisabled: false, manualViewModel: widget.manualViewModel, builderViewModel: widget.viewModel)),
                EmptyDivider(),
                Expanded(
                  flex : 2,
                  child: RotaryCard(
                manualViewModel: widget.manualViewModel,
                isDisabled: false,
                builderViewModel: widget.viewModel,
              ),)
              ]
            ),
          ),
          EmptyDivider(isVertical: true,),
          Expanded(
            flex: 2,
            child: VerticalDegreeCard(manualViewModel: widget.manualViewModel, builderViewModel: widget.viewModel),
          )
        ],)
        );
  }
}


import 'package:flutter/material.dart';
import 'package:robot_launcher_app/features/app_shell/mode_view_model.dart';
import 'package:robot_launcher_app/features/play/scenario_builder_view_model.dart';
import 'package:robot_launcher_app/features/play/widgets/auto_view_model.dart';
import 'package:robot_launcher_app/features/play/widgets/bottom_navigation_bar_scenario.dart';
import 'package:robot_launcher_app/features/play/widgets/delay_slider_card.dart';
import 'package:robot_launcher_app/features/play/widgets/mode_card.dart';
import 'package:robot_launcher_app/features/play/widgets/motors_card.dart';
import 'package:robot_launcher_app/features/play/widgets/rotary_card.dart';
import 'package:robot_launcher_app/features/play/widgets/spin_card.dart';
import 'package:robot_launcher_app/features/play/widgets/tennis_court_card.dart';
import 'package:robot_launcher_app/features/play/widgets/time_line_list_view.dart';
import 'package:robot_launcher_app/features/play/widgets/vertical_degree_card.dart';
import 'package:robot_launcher_app/shared/constants/assets.dart';
import 'package:robot_launcher_app/shared/constants/themes.dart';
import 'package:robot_launcher_app/shared/widgets/buttons.dart';
import 'package:robot_launcher_app/shared/widgets/card.dart';
import 'package:robot_launcher_app/shared/widgets/dividers.dart';
import 'package:robot_launcher_app/features/play/manual_view_model.dart';
import 'package:robot_launcher_app/features/play/scenario_model.dart';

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
  const ScenarioBuilderPage({
    super.key,
    required this.viewModel,
    required this.modeViewModel,
    required this.manualViewModel,
    required this.isDisabled,
    required this.autoViewModel,
  });

  final ScenarioBuilderViewModel viewModel;
  final ModeViewModel modeViewModel;
  final ManualViewModel manualViewModel;
  final bool isDisabled;
  final AutoViewModel autoViewModel;

  @override
  State<ScenarioBuilderPage> createState() =>
      _ScenarioBuilderPageState();
}

class _ScenarioBuilderPageState extends State<ScenarioBuilderPage> {
  ScenarioBuilderViewModel get _viewModel => widget.viewModel;

  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(
      text: _viewModel.name,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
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

  // ---------------------------------------------------------------------------
  // Save Bottom Sheet
  // ---------------------------------------------------------------------------

  Future<void> _showSaveSheet() async {
    int repeat = _viewModel.repeat;

    final isSaved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: Dimensions.bodyPadding,
                right: Dimensions.bodyPadding,
                top: 12,
                bottom: MediaQuery.viewInsetsOf(context).bottom + 12,
              ),
              child: SingleChildScrollView(
                child: AppCard(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Save Scenario',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),

                        const SizedBox(height: 24),

                        TextField(
                          controller: _nameController,
                          textInputAction: TextInputAction.done,
                          decoration: const InputDecoration(
                            labelText: 'Scenario Name',
                            border: OutlineInputBorder(),
                          ),
                          onChanged: _viewModel.editName,
                        ),

                        const SizedBox(height: 20),

                        Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Repeat',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium,
                            ),

                            Row(
                              children: [
                                IconButton(
                                  onPressed: repeat > 1
                                      ? () {
                                          setModalState(() {
                                            repeat--;
                                          });

                                          _viewModel.editRepeat(repeat);
                                        }
                                      : null,
                                  icon: const Icon(Icons.remove),
                                ),

                                SizedBox(
                                  width: 32,
                                  child: Text(
                                    '$repeat',
                                    textAlign: TextAlign.center,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium,
                                  ),
                                ),

                                IconButton(
                                  onPressed: () {
                                    setModalState(() {
                                      repeat++;
                                    });

                                    _viewModel.editRepeat(repeat);
                                  },
                                  icon: const Icon(Icons.add),
                                ),
                              ],
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        ListenableBuilder(
                          listenable: _viewModel,
                          builder: (context, child) {
                            return Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.stretch,
                              children: [
                                if (_viewModel.saveError != null) ...[
                                  Text(
                                    _viewModel.saveError!,
                                    style: const TextStyle(
                                      color: Colors.red,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                ],

                                GreenButton(
                                  text: _viewModel.isSaving
                                      ? 'Saving...'
                                      : 'Save',
                                  isDisabled: _viewModel.isSaving,
                                  onPressed: () async {
                                    final success =
                                        await _viewModel.save();

                                    if (!sheetContext.mounted) return;

                                    if (success) {
                                      Navigator.pop(
                                        sheetContext,
                                        true,
                                      );
                                    }
                                  },
                                ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    // Only close ScenarioBuilderPage after a successful save.
    if (isSaved == true && mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, child) {
        final isAutoShot = _viewModel.shot is AutoShot;

        return Scaffold(
          appBar: AppBar(
            backgroundColor: Palet.secondBackground,
            title: const Text('Scenario Builder'),
            centerTitle: true,
          ),

          body: SingleChildScrollView(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(
                    top: Dimensions.bodyPadding,
                    left: Dimensions.bodyPadding,
                    right: Dimensions.bodyPadding,
                  ),
                  child: ModeCard(viewModel: _viewModel),
                ),

                if (isAutoShot)
                  AutoPage(
                    key: const ValueKey('auto'),
                    viewModel: _viewModel,
                    onManualPressed: _switchToManual,
                    autoViewModel: widget.autoViewModel,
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: Dimensions.bodyPadding,
                  ),
                  child: Column(
                    children: [
                      GreenButton(
                        isDisabled: widget.isDisabled,
                        iconPath: AppAssets.tennisBall,
                        text: 'Launch!',
                        onPressed: () =>
                            widget.manualViewModel.launch(),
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
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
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

                const SizedBox(
                  height: scenarioPageBottomPadding,
                ),
              ],
            ),
          ),

          bottomNavigationBar: BottomScenarioButton(
            onPressed: _showSaveSheet,
          ),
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
    required this.autoViewModel,
  });

  final AutoViewModel autoViewModel;

  final ScenarioBuilderViewModel viewModel;
  final VoidCallback onManualPressed;

  @override
  State<AutoPage> createState() => _AutoPageState();
}

class _AutoPageState extends State<AutoPage> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        top: scenarioPageTopPadding,
      ),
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
                    child: TennisCourtCard(
                      autoViewModel: widget.autoViewModel,
                      viewModel: widget.viewModel,
                    ),
                  ),
                ),
              ],
            ),
          ),

          EmptyDivider(),

          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Dimensions.bodyPadding,
            ),
            child: SpinCard(viewModel: widget.viewModel),
          ),
        ],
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
      padding: const EdgeInsets.only(
        left: Dimensions.bodyPadding,
        right: Dimensions.bodyPadding,
        top: Dimensions.bodyPadding,
      ),
      child: Column(
        children: [
          Expanded(
            flex: 3,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: 2,
                    child: MotorsCard(
                      isDisabled: false,
                      manualViewModel: widget.manualViewModel,
                      builderViewModel: widget.viewModel,
                    ),
                  ),

                  SizedBox(width: degreeCardSpacing),

                  Expanded(
                    flex: 1,
                    child: VerticalDegreeCard(
                      manualViewModel: widget.manualViewModel,
                      builderViewModel: widget.viewModel,
                    ),
                  ),
                ],
              ),
            ),
          ),

          SizedBox(height: degreeCardSpacing),

          Expanded(
            flex: 2,
            child: Center(
              child: SizedBox(
                width: 400,
                child: RotaryCard(
                  manualViewModel: widget.manualViewModel,
                  isDisabled: false,
                  builderViewModel: widget.viewModel,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

}

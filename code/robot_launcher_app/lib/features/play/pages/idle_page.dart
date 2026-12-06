
import 'package:flutter/material.dart';

import 'package:robot_launcher_app/features/app_shell/mode_view_model.dart';
import 'package:robot_launcher_app/features/play/idle_view_model.dart';
import 'package:robot_launcher_app/features/play/widgets/auto_view_model.dart';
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
    required this.onScenarioPressed,
    required this.onEditPressed,
    required this.onDeletePressed,
    required this.idleViewModel,
    required this.autoViewModel,
  });

  final bool isDisabled;

  final ModeViewModel modeViewModel;

  final VoidCallback onNewPressed;
  final ValueChanged<String> onScenarioPressed;
  final ValueChanged<String> onEditPressed;
  final ValueChanged<String> onDeletePressed;

  final IdleViewModel idleViewModel;
  final AutoViewModel autoViewModel;

  @override
  State<IdlePage> createState() => _IdlePageState();
}

class _IdlePageState extends State<IdlePage> {
  Position? _selectedTab;

  @override
  void initState() {
    super.initState();
    widget.idleViewModel.loadScenarios();
  }

  void _onTabPressed(Position position) {
    final isOpening = _selectedTab != position;

    setState(() {
      _selectedTab = isOpening ? position : null;
    });

    if (isOpening) {
      widget.modeViewModel.setPage(
        position == Position.right
            ? PageState.scenario
            : PageState.smart,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDisabled =
        widget.isDisabled || widget.modeViewModel.isStopped;

    final stopButton = widget.modeViewModel.isStopped
        ? GreenButton(
            iconPath: AppAssets.start,
            onPressed: () {
              setState(widget.modeViewModel.switchStop);
            },
            text: 'Start',
            isDisabled: widget.isDisabled,
          )
        : RedButton(
            text: 'Stop',
            onPressed: () {
              setState(widget.modeViewModel.switchStop);
            },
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
          padding: EdgeInsets.symmetric(
            vertical: Dimensions.bodyPadding,
          ),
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
                          autoViewModel: widget.autoViewModel,
                          isDisabled: isDisabled,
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
                              style: TextStyle(
                                fontWeight: .bold,
                                fontSize: 20,
                              ),
                            ),
                            HorizonDivider(),
                            Expanded(
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text("coming soon")
                                  // RedButton(
                                  //   text: 'Hard',
                                  //   onPressed: () {},
                                  // ),
                                  // WhiteButton(
                                  //   text: 'Medium',
                                  //   onPressed: () {},
                                  // ),
                                  // GreenButton(
                                  //   text: 'Easy',
                                  //   onPressed: () {},
                                  // ),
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
                        child: Column(
                          children: [
                            // GreenButton(
                            //   iconPath: AppAssets.random,
                            //   text: widget.modeViewModel.isRandom
                            //       ? 'Normal'
                            //       : 'Random',
                            //   isDisabled: widget.isDisabled ||
                            //       widget.modeViewModel.isStopped,
                            //   onPressed: () {
                            //     setState(
                            //       widget.modeViewModel.switchRandom,
                            //     );
                            //   },
                            // ),

                            // EmptyDivider(),

                            Expanded(
                              child: AnimatedBuilder(
                                animation: widget.idleViewModel,
                                builder: (context, child) {
                                  final viewModel =
                                      widget.idleViewModel;

                                  if (viewModel.isLoading) {
                                    return const Center(
                                      child: CircularProgressIndicator(),
                                    );
                                  }

                                  if (viewModel.error != null) {
                                    return const Center(
                                      child: Text(
                                        'Failed to load scenarios',
                                      ),
                                    );
                                  }

                                  return ScenariosListView(
                                    scenarios: viewModel.scenarios,
                                    onNewPressed: widget.onNewPressed,
                                    isDisabled: isDisabled,

                                    onScenarioPressed: (id) {
                                      if (isDisabled) return;

                                      widget.modeViewModel
                                          .setPage(.manual);

                                      widget.onScenarioPressed(id);
                                    },

                                    onEditPressed:
                                        widget.onEditPressed,

                                    onDeletePressed:
                                        widget.onDeletePressed,
                                  );
                                },
                              ),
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
                      isDisabled: isDisabled,
                    ),

                    EmptyDivider(),

                    GreenButton(
                      isDisabled: isDisabled,
                      iconPath: AppAssets.tennisBall,
                      text: 'Launch!',
                      onPressed: () {
                        // To be implemented.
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

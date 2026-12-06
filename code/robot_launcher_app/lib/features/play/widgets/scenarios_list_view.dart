
import 'package:flutter/material.dart';
import 'package:robot_launcher_app/features/play/scenario_model.dart';
import 'package:robot_launcher_app/shared/widgets/tab_item.dart';
import 'package:robot_launcher_app/shared/constants/assets.dart';
import 'package:robot_launcher_app/shared/widgets/buttons.dart';
import 'package:robot_launcher_app/shared/widgets/dividers.dart';

class ScenariosListView extends StatefulWidget {
  const ScenariosListView({
    super.key,
    required this.scenarios,
    required this.onNewPressed,
    required this.onScenarioPressed,
    required this.onEditPressed,
    required this.onDeletePressed,
    this.isDisabled = false,
  });

  final VoidCallback onNewPressed;
  final List<ScenarioHeader> scenarios;

  final ValueChanged<String> onScenarioPressed;
  final ValueChanged<String> onEditPressed;
  final ValueChanged<String> onDeletePressed;

  final bool isDisabled;

  @override
  State<ScenariosListView> createState() =>
      _ScenariosListViewState();
}

class _ScenariosListViewState extends State<ScenariosListView> {
  String? _selectedScenarioId;

  ScenarioHeader? get _selectedScenario {
    if (_selectedScenarioId == null) return null;

    for (final scenario in widget.scenarios) {
      if (scenario.id == _selectedScenarioId) {
        return scenario;
      }
    }

    return null;
  }

  void _selectScenario(String id) {
    setState(() {
      _selectedScenarioId = id;
    });
  }

  void _closeSelection() {
    setState(() {
      _selectedScenarioId = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final selectedScenario = _selectedScenario;

    // Normal mode
    if (selectedScenario == null) {
      return Column(
        children: [
          Text(
            'Saved Scenarios',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          HorizonDivider(hasPadding: false),

          Expanded(
            child: ListView.builder(
              itemCount: widget.scenarios.length,
              itemBuilder: (context, index) {
                final header = widget.scenarios[index];

                return TabItem(
                  header: header,
                  onPressed: () => _selectScenario(header.id),
                );
              },
            ),
          ),

          HorizonDivider(hasPadding: false),

          GreenButton(
            text: 'Add New',
            onPressed: widget.onNewPressed,
            iconPath: AppAssets.newCross,
          ),
        ],
      );
    }

    // Selection mode
    return Column(
      children: [
        Row(
          children: [
            IconButton(
              onPressed: _closeSelection,
              icon: const Icon(Icons.arrow_back),
            ),

            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                reverse: true,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 12,
                  ),
                  child: Text(
                    selectedScenario.title,
                    maxLines: 1,
                    softWrap: false,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),

        HorizonDivider(hasPadding: false),

        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              GreenButton(
                text: 'Run',
                isDisabled: widget.isDisabled,
                onPressed: () {
                  widget.onScenarioPressed(selectedScenario.id);
                },
              ),

              WhiteButton(
                text: 'Edit',
                onPressed: () {
                  widget.onEditPressed(selectedScenario.id);
                },
              ),

              RedButton(
                text: 'Delete',
                onPressed: () {
                  widget.onDeletePressed(selectedScenario.id);
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

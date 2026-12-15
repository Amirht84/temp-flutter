
import 'package:core/core.dart';
import 'package:flutter/material.dart';

import 'package:robot_launcher_app/features/app_shell/mode_view_model.dart';
import 'package:robot_launcher_app/features/play/pages/idle_page.dart';
import 'package:robot_launcher_app/features/play/pages/scenario_builder_page.dart';
import 'package:robot_launcher_app/features/play/pages/scenario_player_page.dart';
import 'package:robot_launcher_app/features/play/manual_view_model.dart';
import 'package:robot_launcher_app/features/play/idle_view_model.dart';
import 'package:robot_launcher_app/features/play/scenario_builder_view_model.dart';
import 'package:robot_launcher_app/features/play/scenario_player_view_model.dart';
import 'package:robot_launcher_app/features/play/scenario_repository.dart';
import 'package:robot_launcher_app/features/play/widgets/auto_view_model.dart';

class PlayPage extends StatefulWidget {
  const PlayPage({
    super.key,
    required this.modeViewModel,
    this.isDisabled = false,
    required this.repo,
  });

  final ModeViewModel modeViewModel;
  final bool isDisabled;
  final BleRepository repo;

  @override
  State<PlayPage> createState() => _PlayPageState();
}

class _PlayPageState extends State<PlayPage> {
  late final ManualViewModel _manualViewModel;
  late final AutoViewModel _autoViewModel;
  late final ScenarioRepository _scenarioRepository;
  late final IdleViewModel _idleViewModel;

  bool _isOpeningBuilder = false;
  bool _isOpeningPlayer = false;
  bool _isDeletingScenario = false;

  @override
  void initState() {
    super.initState();

    _manualViewModel = ManualViewModel(widget.repo);
    _autoViewModel = AutoViewModel(widget.repo);
    _scenarioRepository = ScenarioRepository();
    _idleViewModel = IdleViewModel(_scenarioRepository);
  }

  // Create / Edit Scenario Builder

  Future<void> _openScenarioBuilder({
    String? scenarioId,
  }) async {
    if (_isOpeningBuilder) return;

    widget.modeViewModel.setPage(PageState.manual);

    setState(() {
      _isOpeningBuilder = true;
    });

    ScenarioBuilderViewModel? viewModel;

    try {
      if (scenarioId == null) {
        viewModel = await ScenarioBuilderViewModel.create(
          _scenarioRepository,
        );
      } else {
        viewModel = await ScenarioBuilderViewModel.edit(
          _scenarioRepository,
          scenarioId,
        );
      }

      if (!mounted) {
        viewModel.dispose();
        return;
      }

      final isSaved = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (context) => ScenarioBuilderPage(
            autoViewModel: _autoViewModel,
            modeViewModel: widget.modeViewModel,
            manualViewModel: _manualViewModel,
            isDisabled: widget.isDisabled,
            viewModel: viewModel!,
          ),
        ),
      );

      viewModel.dispose();
      viewModel = null;

      if (isSaved == true) {
        await _idleViewModel.loadScenarios();
      }
    } catch (e) {
      viewModel?.dispose();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              scenarioId == null
                  ? 'Failed to create scenario: $e'
                  : 'Failed to edit scenario: $e',
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isOpeningBuilder = false;
        });
      }
    }
  }

  // Run Scenario

  Future<void> _openScenarioPlayer(String scenarioId) async {
    if (_isOpeningPlayer) return;

    setState(() {
      _isOpeningPlayer = true;
    });

    ScenarioPlayerViewModel? viewModel;
    bool enteredScenarioMode = false;

    try {
      viewModel = await ScenarioPlayerViewModel.create(
        repo: widget.repo,
        repository: _scenarioRepository,
        scenarioId: scenarioId,
        manualViewModel: _manualViewModel,
      );

      if (!mounted) return;

      // The player must use the scenario mode (SEQUENCE/RANDOM), not
      // the regular Play page mode (MANUAL).
      widget.modeViewModel.setPage(PageState.scenario);
      enteredScenarioMode = true;
      await widget.modeViewModel.pushMode();

      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => ScenarioPlayerPage(
            modeViewModel: widget.modeViewModel,
            viewModel: viewModel!,
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to open scenario: $e'),
          ),
        );
      }
    } finally {
      // Restore the regular Play page mode after leaving the player.
      if (enteredScenarioMode && mounted) {
        widget.modeViewModel.setPage(PageState.play);
      }

      viewModel?.dispose();

      if (mounted) {
        setState(() {
          _isOpeningPlayer = false;
        });
      }
    }
  }

  // Edit Scenario

  Future<void> _editScenario(String scenarioId) async {
    await _openScenarioBuilder(
      scenarioId: scenarioId,
    );
  }

  // Delete Scenario

  Future<void> _deleteScenario(String scenarioId) async {
    if (_isDeletingScenario) return;

    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Scenario'),
        content: const Text(
          'Are you sure you want to delete this scenario?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(false);
            },
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(true);
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (shouldDelete != true || !mounted) return;

    setState(() {
      _isDeletingScenario = true;
    });

    try {
      await _scenarioRepository.deleteScenario(scenarioId);
      await _idleViewModel.loadScenarios();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to delete scenario: $e'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isDeletingScenario = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _manualViewModel.dispose();
    _autoViewModel.dispose();
    _idleViewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IdlePage(
      modeViewModel: widget.modeViewModel,
      isDisabled: widget.isDisabled ||
          _isOpeningPlayer ||
          _isOpeningBuilder ||
          _isDeletingScenario,
      idleViewModel: _idleViewModel,
      onNewPressed: () => _openScenarioBuilder(),
      onScenarioPressed: _openScenarioPlayer,
      onEditPressed: _editScenario,
      onDeletePressed: _deleteScenario,
      autoViewModel: _autoViewModel,
    );
  }
}

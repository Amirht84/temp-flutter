import 'package:flutter/material.dart';
import 'package:robot_launcher_app/features/app_shell/mode_view_model.dart';
import 'package:robot_launcher_app/features/play/scenario_player_view_model.dart';
import 'package:robot_launcher_app/shared/widgets/buttons.dart';

class ScenarioPlayerPage extends StatefulWidget {
  const ScenarioPlayerPage({
    super.key,
    required this.viewModel,
    required this.modeViewModel,
  });

  final ScenarioPlayerViewModel viewModel;
  final ModeViewModel modeViewModel;

  @override
  State<ScenarioPlayerPage> createState() => _ScenarioPlayerPageState();
}

class _ScenarioPlayerPageState extends State<ScenarioPlayerPage> {
  ScenarioPlayerViewModel get _viewModel => widget.viewModel;

  bool _isModeTransitioning = false;

  @override
  void initState() {
    super.initState();
    _viewModel.addListener(_playerListener);
  }

  @override
  void dispose() {
    _viewModel.removeListener(_playerListener);
    super.dispose();
  }

  void _playerListener() {
    if (_viewModel.isCompleted) {
      _updateMode(stop: true).catchError(_showError);
    }
  }

  Future<void> _updateMode({required bool stop}) async {
    if (!mounted || _isModeTransitioning) return;

    final isAlreadyStopped = widget.modeViewModel.isStopped;
    if (isAlreadyStopped == stop) return;

    setState(() {
      _isModeTransitioning = true;
    });

    try {
      // switchStop is a toggle, so call it only when a change is needed.
      widget.modeViewModel.switchStop();

      // MainPage also listens to ModeViewModel and pushes the mode.
      // Awaiting this call ensures the mode command has completed before
      // the scenario starts sending its next commands.
      await widget.modeViewModel.pushMode();
    } finally {
      if (mounted) {
        setState(() {
          _isModeTransitioning = false;
        });
      }
    }
  }

  Future<void> _startScenario() async {
    if (_isModeTransitioning) return;

    try {
      // If the robot is in STOP, leave STOP and wait until the new mode
      // reaches the robot before starting the scenario playback.
      await _updateMode(stop: false);
      await _viewModel.start();
    } catch (e) {
      _showError(e);
    }
  }

  Future<void> _stopScenario() async {
    _viewModel.stop();

    try {
      await _updateMode(stop: true);
    } catch (e) {
      _showError(e);
    }
  }

  void _showError(Object error) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Failed to update robot mode: $error')),
    );
  }

  String _statusText(PlayerStatus status) {
    return switch (status) {
      PlayerStatus.ready => 'Ready',
      PlayerStatus.running => 'Running',
      PlayerStatus.paused => 'Paused',
      PlayerStatus.completed => 'Completed',
      PlayerStatus.error => 'Error',
    };
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _viewModel,
      builder: (context, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Scenario Player'),
            centerTitle: true,
          ),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _statusText(_viewModel.status),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 16),
                if (_viewModel.errorMessage != null) ...[
                  Text(
                    _viewModel.errorMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red),
                  ),
                  const SizedBox(height: 16),
                ],
                GreenButton(
                  text: _viewModel.isPaused
                      ? 'Resume'
                      : _viewModel.isRunning
                          ? 'Running...'
                          : 'Start',
                  isDisabled: _viewModel.isRunning || _isModeTransitioning,
                  onPressed: _viewModel.isPaused
                      ? _viewModel.resume
                      : _startScenario,
                ),
                const SizedBox(height: 12),
                WhiteButton(
                  text: 'Pause',
                  isDisabled: !_viewModel.isRunning || _isModeTransitioning,
                  onPressed: _viewModel.pause,
                ),
                const SizedBox(height: 12),
                RedButton(
                  text: 'Stop',
                  isDisabled: _viewModel.status == PlayerStatus.ready ||
                      _viewModel.status == PlayerStatus.completed ||
                      _isModeTransitioning,
                  onPressed: _stopScenario,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

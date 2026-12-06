
import 'package:flutter/material.dart';

import 'package:robot_launcher_app/features/play/scenario_player_view_model.dart';
import 'package:robot_launcher_app/shared/widgets/buttons.dart';

class ScenarioPlayerPage extends StatefulWidget {
  const ScenarioPlayerPage({
    super.key,
    required this.viewModel,
  });

  final ScenarioPlayerViewModel viewModel;

  @override
  State<ScenarioPlayerPage> createState() =>
      _ScenarioPlayerPageState();
}

class _ScenarioPlayerPageState extends State<ScenarioPlayerPage> {
  ScenarioPlayerViewModel get _viewModel => widget.viewModel;

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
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
                  isDisabled: _viewModel.isRunning ||
                      _viewModel.isCompleted,
                  onPressed: _viewModel.isPaused
                      ? _viewModel.resume
                      : _viewModel.start,
                ),

                const SizedBox(height: 12),

                WhiteButton(
                  text: 'Pause',
                  isDisabled: !_viewModel.isRunning,
                  onPressed: _viewModel.pause,
                ),

                const SizedBox(height: 12),

                RedButton(
                  text: 'Stop',
                  isDisabled: _viewModel.status == PlayerStatus.ready ||
                      _viewModel.status == PlayerStatus.completed,
                  onPressed: _viewModel.stop,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

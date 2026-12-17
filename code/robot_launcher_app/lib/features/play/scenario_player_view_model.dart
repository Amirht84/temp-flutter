
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:core/core.dart';

import 'package:robot_launcher_app/features/play/manual_view_model.dart';

import 'package:robot_launcher_app/features/play/scenario_repository.dart';
import 'package:robot_launcher_app/features/play/scenario_model.dart';
import 'package:robot_launcher_app/models/tennis_shot_calculator.dart';

enum PlayerStatus {
  ready,
  running,
  paused,
  completed,
  error,
}

class ScenarioPlayerViewModel extends ChangeNotifier {
  final ScenarioRepository _repository;
  final ManualViewModel _manualViewModel;
  final BleRepository _repo;

  ScenarioModel? _scenario;

  PlayerStatus _status = PlayerStatus.ready;

  int _currentShotIndex = 0;
  int _runId = 0;

  String? _errorMessage;

  ScenarioPlayerViewModel._({
    required ScenarioRepository repository,
    required ManualViewModel manualViewModel,
    required BleRepository repo,
  })  : _repository = repository,
        _manualViewModel = manualViewModel,
        _repo = repo;

  // ------------------------------------------------------------
  // Factory
  // ------------------------------------------------------------

  static Future<ScenarioPlayerViewModel> create({
    required ScenarioRepository repository,
    required String scenarioId,
    required ManualViewModel manualViewModel,
    required BleRepository repo,
  }) async {
    final viewModel = ScenarioPlayerViewModel._(
      repository: repository,
      manualViewModel: manualViewModel,
      repo: repo,
    );

    await viewModel._loadScenario(scenarioId);

    return viewModel;
  }

  Future<void> _loadScenario(String scenarioId) async {
    try {
      _scenario = await _repository.loadScenario(scenarioId);
      _status = PlayerStatus.ready;
    } catch (e) {
      _status = PlayerStatus.error;
      _errorMessage = e.toString();
    }

    notifyListeners();
  }

  // ------------------------------------------------------------
  // Getters
  // ------------------------------------------------------------

  PlayerStatus get status => _status;

  ScenarioModel? get scenario => _scenario;

  int get currentShotIndex => _currentShotIndex;

  int get shotsCount => _scenario?.shotsCount ?? 0;

  String? get errorMessage => _errorMessage;

  bool get isRunning => _status == PlayerStatus.running;

  bool get isPaused => _status == PlayerStatus.paused;

  bool get isCompleted => _status == PlayerStatus.completed;

  // ------------------------------------------------------------
  // Playback controls
  // ------------------------------------------------------------

  Future<void> start() async {
    if (_scenario == null) return;

    if (_status == PlayerStatus.running ||
        _status == PlayerStatus.paused) {
      return;
    }

    if (_status == PlayerStatus.completed) {
      _currentShotIndex = 0;
    }

    _errorMessage = null;

    final runId = ++_runId;

    _status = PlayerStatus.running;
    notifyListeners();

    await _playScenario(runId);
  }

  void pause() {
    if (_status != PlayerStatus.running) return;

    _status = PlayerStatus.paused;
    notifyListeners();
  }

  void resume() {
    if (_status != PlayerStatus.paused) return;

    _status = PlayerStatus.running;
    notifyListeners();
  }

  void stop() {
    if (_status == PlayerStatus.ready ||
        _status == PlayerStatus.completed) {
      return;
    }

    // Invalidates the current playback operation.
    _runId++;

    _currentShotIndex = 0;
    _status = PlayerStatus.ready;
    _errorMessage = null;

    notifyListeners();
  }

  // ------------------------------------------------------------
  // Scenario execution
  // ------------------------------------------------------------
Future<void> _playScenario(int runId) async {
  final scenario = _scenario!;
  // Carry the previous shot’s delay across repeats. Only startup has no predecessor.
  var delaySeconds = 5.0;

  try {
    for (int repeat = 0; repeat < scenario.repeat; repeat++) {
      for (int i = 0; i < scenario.shotsCount; i++) {
        if (!_isCurrentRun(runId)) return;

        await _waitWhilePaused(runId);
        if (!_isCurrentRun(runId)) return;

        _currentShotIndex = i;
        notifyListeners();

        // 1. Configure current shot.
        final shot = scenario.getShot(i);
        await _configureShot(shot);

        if (!_isCurrentRun(runId)) return;

        // 2. Wait before shooting.
        await _waitForDelay(delaySeconds, runId);

        if (!_isCurrentRun(runId)) return;

        await _waitWhilePaused(runId);
        if (!_isCurrentRun(runId)) return;

        // 3. Shoot.
        await _repo.shoot();
        delaySeconds = shot.delay;

        if (!_isCurrentRun(runId)) return;
      }
    }

    if (!_isCurrentRun(runId)) return;

    _status = PlayerStatus.completed;
    notifyListeners();
  } catch (e) {
    if (!_isCurrentRun(runId)) return;

    _status = PlayerStatus.error;
    _errorMessage = e.toString();
    notifyListeners();
  }
}
  // ------------------------------------------------------------
  // Shot configuration
  // ------------------------------------------------------------

  Future<void> _configureShot(ScenarioShot shot) async {
    if (shot is ManualShot) {
      await _configureManualShot(shot);
    } else if (shot is AutoShot) {
      await _configureAutoShot(shot);
    } else {
      throw UnsupportedError(
        'Unsupported shot type: ${shot.runtimeType}',
      );
    }
  }

  Future<void> _configureManualShot(ManualShot shot) async {
    await _manualViewModel.setUpMotor(
      shot.upWheelSpeed.round(),
    );

    await _manualViewModel.setDownMotor(
      shot.downWheelSpeed.round(),
    );

    await _manualViewModel.setHorizonAngle(
      shot.horizontalDegree,
    );

    await _manualViewModel.setVerticAngle(
      shot.verticalDegree,
    );
  }

  Future<void> _configureAutoShot(AutoShot shot) async {
    final solution = TennisShotCalculator.calculateShot(shot.zone);

    if (solution == null) {
      throw StateError(
        'No valid solution for zone ${shot.zone}.',
      );
    }

    final rpm = solution.rpm.round();

    await _repo.setRpm(rpm, rpm);

    await _repo.setAngleH(
      angleH: solution.horizontalAngle,
    );

    await _repo.setAngleV(
      solution.verticalAngle,
    );
  }

  // ------------------------------------------------------------
  // Delay and pause handling
  // ------------------------------------------------------------

  Future<void> _waitForDelay(
    double delayInSeconds,
    int runId,
  ) async {
    int remainingMilliseconds =
        (delayInSeconds * 1000).round();

    const int intervalMilliseconds = 50;

    while (remainingMilliseconds > 0) {
      if (!_isCurrentRun(runId)) return;

      await _waitWhilePaused(runId);

      if (!_isCurrentRun(runId)) return;

      final waitMilliseconds =
          remainingMilliseconds < intervalMilliseconds
              ? remainingMilliseconds
              : intervalMilliseconds;

      await Future.delayed(
        Duration(milliseconds: waitMilliseconds),
      );

      if (!_isCurrentRun(runId)) return;

      // Time spent paused is not subtracted.
      if (_status == PlayerStatus.running) {
        remainingMilliseconds -= waitMilliseconds;
      }
    }
  }

  Future<void> _waitWhilePaused(int runId) async {
    while (_status == PlayerStatus.paused) {
      if (!_isCurrentRun(runId)) return;

      await Future.delayed(
        const Duration(milliseconds: 50),
      );
    }
  }

  // ------------------------------------------------------------
  // Helpers
  // ------------------------------------------------------------

  bool _isCurrentRun(int runId) {
    return runId == _runId;
  }

  @override
  void dispose() {
    _runId++;
    super.dispose();
  }
}

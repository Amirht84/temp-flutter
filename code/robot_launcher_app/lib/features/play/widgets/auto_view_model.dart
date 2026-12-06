import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:robot_launcher_app/models/tennis_shot_calculator.dart';

class AutoViewModel extends ChangeNotifier {
  AutoViewModel(this._bleRepository);

  final BleRepository _bleRepository;

  // ── State ─────────────────────────────────────────

  int? _selectedZone;
  int? get selectedZone => _selectedZone;

  ShotSolution? _currentSolution;
  ShotSolution? get currentSolution => _currentSolution;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isLaunching = false;
  bool get isLaunching => _isLaunching;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool _isConfigured = false;
  bool get isConfigured => _isConfigured;

  // ── Zone selection ────────────────────────────────

  Future<void> selectZone(int zone) async {
    final solution = TennisShotCalculator.calculateShot(zone);

    if (solution == null) {
      _errorMessage = 'No valid solution for this zone.';
      _isConfigured = false;
      notifyListeners();
      return;
    }

    _selectedZone = zone;
    _currentSolution = solution;
    _isLoading = true;
    _isConfigured = false;
    _errorMessage = null;
    notifyListeners();

    try {
      final rpm = solution.rpm.round();

      // Configure flywheel motors.
      await _bleRepository.setRpm(rpm, rpm);

      // Configure horizontal angle.
      await _bleRepository.setAngleH(
        angleH: solution.horizontalAngle,
      );

      // Configure vertical angle.
      await _bleRepository.setAngleV(
        solution.verticalAngle,
      );

      _isConfigured = true;
    } catch (e) {
      _errorMessage = 'Failed to configure robot: $e';
      _isConfigured = false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ── Launch ────────────────────────────────────────

  Future<void> launch() async {
    if (!_isConfigured || _isLoading || _isLaunching) {
      return;
    }

    _isLaunching = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _bleRepository.shoot();
    } catch (e) {
      _errorMessage = 'Failed to launch: $e';
    } finally {
      _isLaunching = false;
      notifyListeners();
    }
  }

  // ── Error handling ────────────────────────────────

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}


import 'package:flutter/foundation.dart';
import 'package:robot_launcher_app/features/play/scenario_model.dart';
import 'package:robot_launcher_app/features/play/scenario_repository.dart';

class ScenarioBuilderViewModel extends ChangeNotifier {
  ScenarioBuilderViewModel._(this._repository, this._model);

  // Create new scenario
  static Future<ScenarioBuilderViewModel> create(
    ScenarioRepository repository,
  ) async {
    final model = await repository.createScenario();

    return ScenarioBuilderViewModel._(repository, model);
  }

  // Edit existing scenario
  static Future<ScenarioBuilderViewModel> edit(
    ScenarioRepository repository,
    String scenarioId,
  ) async {
    final model = await repository.loadScenario(scenarioId);

    return ScenarioBuilderViewModel._(repository, model);
  }

  final ScenarioRepository _repository;
  final ScenarioModel _model;

  int _shotIndex = 0;

  bool _isSaving = false;
  String? _saveError;

  // Read

  String get name => _model.name;
  int get repeat => _model.repeat;
  int get shotIndex => _shotIndex;
  ScenarioShot get shot => _model.getShot(_shotIndex);
  List<ScenarioShot> get shots => _model.shots;
  int get shotsCount => _model.shotsCount;

  bool get isSaving => _isSaving;
  String? get saveError => _saveError;

  // Save

  Future<bool> save() async {
    if (_isSaving) return false;

    _isSaving = true;
    _saveError = null;
    notifyListeners();

    try {
      await _repository.saveScenario(_model);
      return true;
    } catch (e) {
      _saveError = e.toString();
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  // Add

  void addNewShot() {
    _model.addShotAfter(_shotIndex);
    _shotIndex++;
    notifyListeners();
  }

  void addNewShotToEnd() {
    _model.addShotToEnd(_shotIndex);
    _shotIndex = _model.shotsCount - 1;
    notifyListeners();
  }

  // Convert

  void convertCurrentShotToAuto() {
    _model.convertToAuto(_shotIndex);
    notifyListeners();
  }

  void convertCurrentShotToManual() {
    _model.convertToManual(_shotIndex);
    notifyListeners();
  }

  // Edit

  void editName(String name) {
    if (_model.name == name) return;

    _model.editName(name);
    notifyListeners();
  }

  void editRepeat(int repeat) {
    if (_model.repeat == repeat) return;

    _model.editRepeat(repeat);
    notifyListeners();
  }

  void editShot(double delay) {
    _model.editDelay(_shotIndex, delay);
    notifyListeners();
  }

  void editAutoShot({
    int? zone,
    SpinType? spin,
    double? delay,
  }) {
    _model.editAutoShot(
      _shotIndex,
      zone: zone,
      spin: spin,
      delay: delay,
    );

    if (zone != null || spin != null || delay != null) {
      notifyListeners();
    }
  }

  void editManualShot({
    double? upWheelSpeed,
    double? downWheelSpeed,
    double? horizontalDegree,
    double? verticalDegree,
    double? delay,
  }) {
    _model.editManualShot(
      _shotIndex,
      upWheelSpeed: upWheelSpeed,
      downWheelSpeed: downWheelSpeed,
      horizontalDegree: horizontalDegree,
      verticalDegree: verticalDegree,
      delay: delay,
    );

    if (upWheelSpeed != null ||
        downWheelSpeed != null ||
        horizontalDegree != null ||
        verticalDegree != null ||
        delay != null) {
      notifyListeners();
    }
  }

  // Navigation

  void changeIndex(int index) {
    if (index < 0 || index >= _model.shotsCount) return;

    _shotIndex = index;
    notifyListeners();
  }

  // Delete shot

  void deleteShot() {
    _model.deleteShot(_shotIndex);

    if (_shotIndex >= _model.shotsCount) {
      _shotIndex = _model.shotsCount - 1;
    }

    notifyListeners();
  }
}

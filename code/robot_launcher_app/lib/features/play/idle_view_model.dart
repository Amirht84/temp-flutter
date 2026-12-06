
import 'package:flutter/material.dart';
import 'package:robot_launcher_app/features/play/scenario_model.dart';
import 'package:robot_launcher_app/features/play/scenario_repository.dart';

class IdleViewModel extends ChangeNotifier {
  IdleViewModel(this._repository);

  final ScenarioRepository _repository;

  List<ScenarioHeader> _scenarios = [];
  bool _isLoading = false;
  String? _error;

  List<ScenarioHeader> get scenarios => List.unmodifiable(_scenarios);
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadScenarios() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _scenarios = await _repository.getAllHeaders();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

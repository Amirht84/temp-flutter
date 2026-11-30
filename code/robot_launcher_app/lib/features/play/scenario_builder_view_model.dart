import 'package:flutter/foundation.dart';
import 'package:robot_launcher_app/features/play/scenario_model.dart';


class ScenarioBuilderViewModel extends ChangeNotifier {
  ScenarioBuilderViewModel();

  final ScenarioModel _model = ScenarioModel();

  int _shotIndex = 0;


  // Read

  String get name => _model.name;

  int get repeat => _model.repeat;

  int get shotIndex => _shotIndex;

  ScenarioShot get shot => _model.getShot(_shotIndex);

  List<ScenarioShot> get shots => _model.shots;

  int get shotsCount => _model.shotsCount;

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

  // Delete
  void deleteShot() {
    _model.deleteShot(_shotIndex);

    if (_shotIndex >= _model.shotsCount) {
      _shotIndex = _model.shotsCount - 1;
    }

    notifyListeners();
  }
}

// class ScenarioBuilderViewModel extends ChangeNotifier {
//   ScenarioBuilderViewModel() {
//     _shotIndex = 0;
//     _shots = [AutoShot()];
//   }
//   late List<ScenarioShot> _shots;
//   late int _shotIndex;
//   void addNewShot() {
//     final newShot = _shots.isEmpty ? AutoShot() : _newShot;

//     _shotIndex++;
//     _shots.insert(_shotIndex, newShot);

//     notifyListeners();
//   }

//   void convertCurrentShotToAuto() {
//     _shots[_shotIndex] = AutoShot();
//     notifyListeners();
//   }

//   void convertCurrentShotToManual() {
//     _shots[_shotIndex] = ManualShot();
//     notifyListeners();
//   }

//   ScenarioShot get _newShot {
//     return _shots[_shotIndex] is ManualShot ? ManualShot() : AutoShot();
//   }

//   void editShot(double d) {
//     _shots[_shotIndex].delay = d;
//     notifyListeners();
//   }

//   void addNewShotToEnd() {
//     _shots.add(_newShot);
//     _shotIndex = _shots.length - 1;
//     notifyListeners();
//   }

//   void changeIndex(int index) {
//     _shotIndex = index;
//     notifyListeners();
//   }

//   void editAutoShot({int? zone, SpinType? spin, double? delay}) {
//     final shot = _shots[shotIndex] as AutoShot;

//     if (zone != null) shot.zone = zone;
//     if (spin != null) shot.spin = spin;
//     if (delay != null) shot.delay = delay;

//     if (zone != null || spin != null || delay != null) {
//       notifyListeners();
//     }
//   }

//   void editManualShot({
//     double? upWheelSpeed,
//     double? downWheelSpeed,
//     double? horizontalDegree,
//     double? verticalDegree,
//     double? delay,
//   }) {
//     final shot = _shots[shotIndex] as ManualShot;

//     _shots[shotIndex] = ManualShot(
//       upWheelSpeed: upWheelSpeed ?? shot.upWheelSpeed,
//       downWheelSpeed: downWheelSpeed ?? shot.downWheelSpeed,
//       horizontalDegree: horizontalDegree ?? shot.horizontalDegree,
//       verticalDegree: verticalDegree ?? shot.verticalDegree,
//       delay: delay ?? shot.delay,
//     );

//     if (upWheelSpeed != null ||
//         downWheelSpeed != null ||
//         horizontalDegree != null ||
//         verticalDegree != null ||
//         delay != null) {
//       notifyListeners();
//     }
//   }

//   void deleteShot() {
//     if (_shots.isEmpty) return;

//     final wasManual = shot is ManualShot;

//     _shots.removeAt(_shotIndex);

//     if (_shots.isEmpty) {
//       _shots.add(wasManual ? ManualShot() : AutoShot());
//       _shotIndex = 0;
//     } else if (_shotIndex >= _shots.length) {
//       _shotIndex = _shots.length - 1;
//     }

//     notifyListeners();
//   }

//   int get shotIndex => _shotIndex;
//   ScenarioShot get shot => _shots[_shotIndex];
//   List<ScenarioShot> get shots => List.unmodifiable(_shots);
//   int get shotsCount => _shots.length;
// }

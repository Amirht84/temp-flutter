import 'package:flutter/foundation.dart';
import 'package:robot_launcher_app/features/play/widgets/spin_card.dart';

sealed class ScenarioShot {
  ScenarioShot({this.delay = 2});

  double delay;
}

class AutoShot extends ScenarioShot {
  AutoShot({super.delay, this.zone = 1, this.spin = SpinType.flat});

  int zone;
  SpinType spin;
}

class ManualShot extends ScenarioShot {
  ManualShot({
    super.delay,
    this.upWheelSpeed = 0,
    this.downWheelSpeed = 0,
    this.horizontalDegree = 0,
    this.verticalDegree = 25,
  });
  final double upWheelSpeed;
  final double downWheelSpeed;
  final double verticalDegree;
  final double horizontalDegree;
}

enum ShotMode { manual, auto }

class ScenarioBuilderViewModel extends ChangeNotifier {
  ScenarioBuilderViewModel() {
    _shotIndex = 0;
    _shots = [AutoShot()];
  }
  late List<ScenarioShot> _shots;
  late int _shotIndex;
  void addNewShot() {
    final newShot = _shots.isEmpty ? AutoShot() : _newShot;

    _shotIndex++;
    _shots.insert(_shotIndex, newShot);

    notifyListeners();
  }

  void convertCurrentShotToAuto() {
    _shots[_shotIndex] = AutoShot();
    notifyListeners();
  }

  void convertCurrentShotToManual() {
    _shots[_shotIndex] = ManualShot();
    notifyListeners();
  }

  ScenarioShot get _newShot {
    return _shots[_shotIndex] is ManualShot ? ManualShot() : AutoShot();
  }

  void editShot(double d) {
    _shots[_shotIndex].delay = d;
    notifyListeners();
  }

  void addNewShotToEnd() {
    _shots.add(_newShot);
    _shotIndex = _shots.length - 1;
    notifyListeners();
  }

  void changeIndex(int index) {
    _shotIndex = index;
    notifyListeners();
  }

  void editAutoShot({int? zone, SpinType? spin, double? delay}) {
    final shot = _shots[shotIndex] as AutoShot;

    if (zone != null) shot.zone = zone;
    if (spin != null) shot.spin = spin;
    if (delay != null) shot.delay = delay;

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
    final shot = _shots[shotIndex] as ManualShot;

    _shots[shotIndex] = ManualShot(
      upWheelSpeed: upWheelSpeed ?? shot.upWheelSpeed,
      downWheelSpeed: downWheelSpeed ?? shot.downWheelSpeed,
      horizontalDegree: horizontalDegree ?? shot.horizontalDegree,
      verticalDegree: verticalDegree ?? shot.verticalDegree,
      delay: delay ?? shot.delay,
    );

    if (upWheelSpeed != null ||
        downWheelSpeed != null ||
        horizontalDegree != null ||
        verticalDegree != null ||
        delay != null) {
      notifyListeners();
    }
  }

  void deleteShot() {
    if (_shots.isEmpty) return;

    final wasManual = shot is ManualShot;

    _shots.removeAt(_shotIndex);

    if (_shots.isEmpty) {
      _shots.add(wasManual ? ManualShot() : AutoShot());
      _shotIndex = 0;
    } else if (_shotIndex >= _shots.length) {
      _shotIndex = _shots.length - 1;
    }

    notifyListeners();
  }

  int get shotIndex => _shotIndex;
  ScenarioShot get shot => _shots[_shotIndex];
  List<ScenarioShot> get shots => List.unmodifiable(_shots);
  int get shotsCount => _shots.length;
}

import 'package:flutter/foundation.dart';
import 'package:robot_launcher_app/features/play/widgets/spin_card.dart';

abstract class ScenarioShot {
  ScenarioShot({this.delay = 2});

  int delay;
}

class AutoShot extends ScenarioShot {
  AutoShot({
    super.delay,
    this.zone = 1,
    this.spin = SpinType.flat,
  });

  int zone;
  SpinType spin;
}

class ManualShot extends ScenarioShot {
  ManualShot({
    super.delay,
    this.position = 0,
    this.speed = 0,
  });
  double position;
  double speed;
}

enum ShotMode {
  manual,
  auto,
}

class ScenarioBuilderViewModel extends ChangeNotifier {
  ScenarioBuilderViewModel() {
    _mode = .auto;
    _shotIndex = 0;
    _shots = [_newShot];
  }
  late List<ScenarioShot> _shots;
  late int _shotIndex;
  late ShotMode _mode;
  void addNewShot() {
    _shotIndex += 1;
    _shots.insert(_shotIndex, _newShot);
    notifyListeners();
  }
  ScenarioShot get _newShot { return _mode == .manual ? ManualShot() : AutoShot();}
  void addNewShotToEnd() {
    _shots.add(_newShot);
    _shotIndex = _shots.length - 1;
    notifyListeners();
  }

  void changeIndex(int index) {
    _shotIndex = index;
    notifyListeners();
  }

  void editAutoShot({int? zone, SpinType? spin, int? delay}) {
    final shot = _shots[shotIndex] as AutoShot;

    if (zone != null) shot.zone = zone;
    if (spin != null) shot.spin = spin;
    if (delay != null) shot.delay = delay;

    if (zone != null || spin != null || delay != null) {
      notifyListeners();
    }
  }
  void editManualShot(){
    final shot = _shots[shotIndex] as AutoShot;
  }

  void deleteShot() {
    if (_shots.isEmpty) return;

    _shots.removeAt(_shotIndex);

    if (_shots.isEmpty) {
      _shots.add(_newShot);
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

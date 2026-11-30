enum ShotMode { manual, auto }


enum SpinType {
  flat(0),
  topSpin(1),
  slice(2),
  kick(3);

  @override
  String toString() {
    return switch (this) {
      .flat => 'Flat',
      .topSpin => 'TopSpin',
      .slice => 'Slice',
      .kick => 'Kick',
    };
  }

  final int value;
  const SpinType(this.value);
}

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


class ScenarioModel {
  ScenarioModel({
    this.name = 'New Scenario',
    this.repeat = 1,
  }) : _shots = [AutoShot()];

  String name;
  int repeat;

  final List<ScenarioShot> _shots;

  void editName(String name) {
    this.name = name;
  }

  void editRepeat(int repeat) {
    this.repeat = repeat;
  }

  // Read
  List<ScenarioShot> get shots => List.unmodifiable(_shots);

  int get shotsCount => _shots.length;

  ScenarioShot getShot(int index) => _shots[index];

  // Add
  void addShotAfter(int index) {
    final newShot = _createShotLike(_shots[index]);
    _shots.insert(index + 1, newShot);
  }

  void addShotToEnd(int currentIndex) {
    _shots.add(_createShotLike(_shots[currentIndex]));
  }

  ScenarioShot _createShotLike(ScenarioShot shot) {
    return shot is ManualShot ? ManualShot() : AutoShot();
  }

  // Convert
  void convertToAuto(int index) {
    _shots[index] = AutoShot();
  }

  void convertToManual(int index) {
    _shots[index] = ManualShot();
  }

  // Edit
  void editDelay(int index, double delay) {
    _shots[index].delay = delay;
  }

  void editAutoShot(
    int index, {
    int? zone,
    SpinType? spin,
    double? delay,
  }) {
    final shot = _shots[index] as AutoShot;

    if (zone != null) shot.zone = zone;
    if (spin != null) shot.spin = spin;
    if (delay != null) shot.delay = delay;
  }

  void editManualShot(
    int index, {
    double? upWheelSpeed,
    double? downWheelSpeed,
    double? horizontalDegree,
    double? verticalDegree,
    double? delay,
  }) {
    final shot = _shots[index] as ManualShot;

    _shots[index] = ManualShot(
      upWheelSpeed: upWheelSpeed ?? shot.upWheelSpeed,
      downWheelSpeed: downWheelSpeed ?? shot.downWheelSpeed,
      horizontalDegree: horizontalDegree ?? shot.horizontalDegree,
      verticalDegree: verticalDegree ?? shot.verticalDegree,
      delay: delay ?? shot.delay,
    );
  }

  // Delete
  void deleteShot(int index) {
    final wasManual = _shots[index] is ManualShot;

    _shots.removeAt(index);

    if (_shots.isEmpty) {
      _shots.add(wasManual ? ManualShot() : AutoShot());
    }
  }
}

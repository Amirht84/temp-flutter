class ScenarioHeader {
  const ScenarioHeader({
    required this.id,
    required this.title,
    required this.duration,
    required this.shots,
  });

  final String id;
  final String title;
  final Duration duration;
  final int shots;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'duration': duration.inMilliseconds,
    'shots': shots,
  };

  factory ScenarioHeader.fromJson(Map<String, dynamic> json) {
    return ScenarioHeader(
      id: json['id'] as String,
      title: json['title'] as String,
      duration: Duration(
        milliseconds: json['duration'] as int,
      ),
      shots: json['shots'] as int,
    );
  }
}

enum ShotMode { manual, auto }

enum SpinType {
  flat(0),
  topSpin(1),
  slice(2),
  kick(3);

  final int value;
  const SpinType(this.value);

  @override
  String toString() {
    return switch (this) {
      .flat => 'Flat',
      .topSpin => 'TopSpin',
      .slice => 'Slice',
      .kick => 'Kick',
    };
  }

  static SpinType fromValue(int value) {
    return SpinType.values.firstWhere(
      (spin) => spin.value == value,
      orElse: () => throw FormatException('Invalid spin value: $value'),
    );
  }
}

sealed class ScenarioShot {
  ScenarioShot({this.delay = 2});

  double delay;

  Map<String, dynamic> toJson();

  factory ScenarioShot.fromJson(Map<String, dynamic> json) {
    switch (json['type']) {
      case 'auto':
        return AutoShot.fromJson(json);
      case 'manual':
        return ManualShot.fromJson(json);
      default:
        throw FormatException('Unknown shot type: ${json['type']}');
    }
  }
}

class AutoShot extends ScenarioShot {
  AutoShot({
    super.delay,
    this.zone = 1,
    this.spin = SpinType.flat,
  });

  int zone;
  SpinType spin;

  @override
  Map<String, dynamic> toJson() => {
    'type': 'auto',
    'delay': delay,
    'zone': zone,
    'spin': spin.value,
  };

  factory AutoShot.fromJson(Map<String, dynamic> json) {
    return AutoShot(
      delay: (json['delay'] as num).toDouble(),
      zone: json['zone'] as int,
      spin: SpinType.fromValue(json['spin'] as int),
    );
  }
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

  @override
  Map<String, dynamic> toJson() => {
    'type': 'manual',
    'delay': delay,
    'upWheelSpeed': upWheelSpeed,
    'downWheelSpeed': downWheelSpeed,
    'horizontalDegree': horizontalDegree,
    'verticalDegree': verticalDegree,
  };

  factory ManualShot.fromJson(Map<String, dynamic> json) {
    return ManualShot(
      delay: (json['delay'] as num).toDouble(),
      upWheelSpeed: (json['upWheelSpeed'] as num).toDouble(),
      downWheelSpeed: (json['downWheelSpeed'] as num).toDouble(),
      horizontalDegree: (json['horizontalDegree'] as num).toDouble(),
      verticalDegree: (json['verticalDegree'] as num).toDouble(),
    );
  }
}


class ScenarioModel {
  ScenarioModel({
    required this.id,
    this.name = 'New Scenario',
    this.repeat = 1,
  }) : _shots = [AutoShot()];

  final String id;
  String name;
  int repeat;

  final List<ScenarioShot> _shots;

  // Serialization

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'repeat': repeat,
    'shots': _shots.map((shot) => shot.toJson()).toList(),
  };

  factory ScenarioModel.fromJson(Map<String, dynamic> json) {
    final scenario = ScenarioModel(
      id: json['id'] as String,
      name: json['name'] as String,
      repeat: json['repeat'] as int,
    );

    scenario._shots
      ..clear()
      ..addAll(
        (json['shots'] as List).map(
          (shot) => ScenarioShot.fromJson(
            Map<String, dynamic>.from(shot),
          ),
        ),
      );

    return scenario;
  }

  // Edit Scenario

  void editName(String name) {
    this.name = name;
  }

  void editRepeat(int repeat) {
    this.repeat = repeat;
  }

  // Read

  ScenarioHeader get header {
    final totalDelay = _shots.fold<double>(
      0,
      (sum, shot) => sum + shot.delay,
    );

    return ScenarioHeader(
      id: id,
      title: name,
      duration: Duration(
        milliseconds: (totalDelay * repeat * 1000).round(),
      ),
      shots: shotsCount,
    );
  }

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

  // Edit Shot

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

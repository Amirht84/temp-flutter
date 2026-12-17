import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:robot_launcher_app/features/play/manual_view_model.dart';
import 'package:robot_launcher_app/features/play/scenario_model.dart';
import 'package:robot_launcher_app/features/play/scenario_player_view_model.dart';
import 'package:robot_launcher_app/features/play/scenario_repository.dart';

class _Storage extends ScenarioRepository {
  @override
  Future<ScenarioModel> loadScenario(String id) async {
    return ScenarioModel(id: id, repeat: 2)
      ..convertToManual(0)
      ..editManualShot(0, delay: 2)
      ..addShotAfter(0)
      ..editManualShot(1, delay: 3);
  }
}

class _Robot implements BleRepository {
  final configured = Completer<void>();
  int launches = 0;
  int setups = 0;

  @override
  Future<void> setRpm(int topRpm, int bottomRpm) async {}

  @override
  Future<void> setAngleH({double? x, double? y, required double angleH}) async {}

  @override
  Future<void> setAngleV(double degrees) async {
    setups++;
    await configured.future;
  }

  @override
  Future<void> shoot() async {
    launches++;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('startup delay runs once and follows configuration', (tester) async {
    final robot = _Robot();
    final manual = ManualViewModel(robot);
    final player = await ScenarioPlayerViewModel.create(
      repository: _Storage(),
      scenarioId: 'example',
      manualViewModel: manual,
      repo: robot,
    );
    addTearDown(manual.dispose);
    addTearDown(player.dispose);

    final playback = player.start();
    await tester.pump();
    await tester.pump(const Duration(seconds: 6));
    expect(robot.launches, 0);
    robot.configured.complete();
    await tester.pump();

    for (final seconds in [5, 2, 3, 2]) {
      final before = robot.launches;
      expect(robot.setups, before + 1);
      await tester.pump(Duration(milliseconds: seconds * 1000 - 1));
      expect(robot.launches, before);
      await tester.pump(const Duration(milliseconds: 1));
      expect(robot.launches, before + 1);
    }
    expect(player.isCompleted, isTrue);
    await playback;
  });
}

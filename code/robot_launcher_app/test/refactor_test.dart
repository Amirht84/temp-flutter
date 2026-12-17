import 'dart:async';
import 'dart:io';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:robot_launcher_app/features/app_shell/app_shell_view_model.dart';
import 'package:robot_launcher_app/features/play/scenario_repository.dart';

class FakeBle implements BleRepository {
  final requested = Completer<void>();
  final permission = Completer<bool>();
  int scans = 0;
  @override
  Future<bool> ensurePermissionsAndBluetooth() {
    requested.complete();
    return permission.future;
  }

  @override
  Stream<BleDevice> scanForRobots({Duration? timeout}) {
    scans++;
    return const Stream.empty();
  }

  @override
  Future<void> stopScan() async {}
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late Directory root;
  ScenarioRepository open() =>
      ScenarioRepository(documentsDirectory: () async => root);
  setUp(() {
    root = Directory.systemTemp.createTempSync();
  });
  tearDown(() => root.deleteSync(recursive: true));

  test('save and delete survive failed index replacement', () async {
    final repo = open();
    final a = await repo.createScenario();
    final b = await repo.createScenario();
    await repo.saveScenario(a);
    final index = File('${root.path}/scenarios/metadata.json');
    final backup = index.renameSync('${index.path}.bak');
    final blocker = Directory(index.path)..createSync();
    await repo.saveScenario(b);
    await repo.deleteScenario(a.id);
    blocker.deleteSync();
    backup.renameSync(index.path);
    for (final r in [repo, open()]) {
      expect((await r.getAllHeaders()).single.id, b.id);
    }
    index.writeAsStringSync('{');
    expect((await open().getAllHeaders()).single.id, b.id);
  });

  test('failed initialization can retry', () async {
    var attempts = 0;
    final repo = ScenarioRepository(
      documentsDirectory: () async {
        if (++attempts == 1) throw FileSystemException();
        return root;
      },
    );
    await expectLater(repo.initialize(), throwsA(isA<FileSystemException>()));
    expect(await repo.getAllHeaders(), isEmpty);
  });

  test('drafts stay off disk and failed writes do not poison queue', () async {
    final repo = open();
    await repo.createScenario();
    final a = await repo.createScenario();
    expect(await repo.getAllHeaders(), isEmpty);
    final blocker = Directory('${root.path}/scenarios/scenarios/${a.id}.json')
      ..createSync();
    await expectLater(
      repo.saveScenario(a),
      throwsA(isA<FileSystemException>()),
    );
    expect(await repo.getAllHeaders(), isEmpty);
    blocker.deleteSync();
    final first = repo.saveScenario(a);
    a.editName('updated');
    await Future.wait([first, repo.saveScenario(a)]);
    expect((await open().getAllHeaders()).single.title, 'updated');
  });

  for (final dispose in [false, true]) {
    test(
      'late permission after ${dispose ? "dispose" : "stop"} cannot start scan',
      () async {
        final ble = FakeBle();
        final vm = AppShellViewModel(ble);
        final pending = vm.startScan();
        await ble.requested.future;
        if (dispose) {
          vm.dispose();
        } else {
          await vm.stopScan();
        }
        ble.permission.complete(true);
        await pending;
        expect(ble.scans, 0);
        if (!dispose) {
          expect(vm.isScanning, false);
          vm.dispose();
        }
      },
    );
  }
}

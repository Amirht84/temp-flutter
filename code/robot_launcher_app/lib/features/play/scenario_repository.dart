
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:path_provider/path_provider.dart';
import 'package:robot_launcher_app/features/play/scenario_model.dart';

class ScenarioRepository {
  Directory? _scenariosDirectory;
  Directory? _filesDirectory;
  File? _metadataFile;

  final List<ScenarioHeader> _headers = [];
  final Set<String> _reservedIds = {};

  final Random _random = Random.secure();

  Future<void>? _initFuture;

  // Initialize

  Future<void> initialize() {
    return _initFuture ??= _initialize();
  }

  Future<void> _initialize() async {
    final appDirectory = await getApplicationDocumentsDirectory();

    _scenariosDirectory = Directory(
      '${appDirectory.path}/scenarios',
    );

    _filesDirectory = Directory(
      '${_scenariosDirectory!.path}/scenarios',
    );

    _metadataFile = File(
      '${_scenariosDirectory!.path}/metadata.json',
    );

    await _scenariosDirectory!.create(recursive: true);
    await _filesDirectory!.create(recursive: true);

    if (!await _metadataFile!.exists()) {
      await _metadataFile!.writeAsString('[]');
      return;
    }

    final content = await _metadataFile!.readAsString();
    final List<dynamic> jsonList = jsonDecode(content);

    _headers
      ..clear()
      ..addAll(
        jsonList.map(
          (json) => ScenarioHeader.fromJson(
            Map<String, dynamic>.from(json),
          ),
        ),
      );
  }

  // Create

  Future<ScenarioModel> createScenario() async {
    await initialize();

    final id = await _generateUniqueId();

    _reservedIds.add(id);

    return ScenarioModel(id: id);
  }

  Future<String> _generateUniqueId() async {
    while (true) {
      final bytes = List.generate(
        16,
        (_) => _random.nextInt(256),
      );

      final id = bytes
          .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
          .join();

      final file = File('${_filesDirectory!.path}/$id.json');

      final existsInMetadata = _headers.any(
        (header) => header.id == id,
      );

      final existsInReserved = _reservedIds.contains(id);

      if (!existsInMetadata &&
          !existsInReserved &&
          !await file.exists()) {
        return id;
      }
    }
  }

  // Read

  Future<List<ScenarioHeader>> getAllHeaders() async {
    await initialize();
    return List.unmodifiable(_headers);
  }

  Future<ScenarioModel> loadScenario(String id) async {
    await initialize();

    final file = File('${_filesDirectory!.path}/$id.json');

    if (!await file.exists()) {
      throw FileSystemException('Scenario not found', file.path);
    }

    final content = await file.readAsString();
    final json = Map<String, dynamic>.from(jsonDecode(content));

    return ScenarioModel.fromJson(json);
  }

  // Save

  Future<void> saveScenario(ScenarioModel scenario) async {
    await initialize();

    final file = File(
      '${_filesDirectory!.path}/${scenario.id}.json',
    );

    await file.writeAsString(
      jsonEncode(scenario.toJson()),
      flush: true,
    );

    final header = scenario.header;

    final index = _headers.indexWhere(
      (item) => item.id == scenario.id,
    );

    if (index == -1) {
      _headers.add(header);
    } else {
      _headers[index] = header;
    }

    await _saveMetadata();
  }

  // Delete

  Future<void> deleteScenario(String id) async {
    await initialize();

    final file = File('${_filesDirectory!.path}/$id.json');

    if (await file.exists()) {
      await file.delete();
    }

    _headers.removeWhere((header) => header.id == id);
    _reservedIds.remove(id);

    await _saveMetadata();
  }

  // Private

  Future<void> _saveMetadata() async {
    await _metadataFile!.writeAsString(
      jsonEncode(
        _headers.map((header) => header.toJson()).toList(),
      ),
      flush: true,
    );
  }
}

import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:robot_launcher_app/features/play/scenario_model.dart';

class ScenarioRepository {
  ScenarioRepository({Future<Directory> Function()? documentsDirectory})
    : _documentsDirectory =
          documentsDirectory ?? getApplicationDocumentsDirectory;

  final Future<Directory> Function() _documentsDirectory;
  final _random = Random.secure();
  final _headers = <String, ScenarioHeader>{};
  late Directory _files;
  late File _metadata;
  Future<void>? _initFuture;
  Future<void> _writes = Future.value();

  Future<void> initialize() => _initFuture ??= _initialize().catchError((
    Object error,
    StackTrace stack,
  ) {
    _initFuture = null;
    Error.throwWithStackTrace(error, stack);
  });

  Future<void> _initialize() async {
    final root = await _documentsDirectory();
    _files = Directory('${root.path}/scenarios/scenarios');
    await _files.create(recursive: true);
    _metadata = File('${_files.parent.path}/metadata.json');

    // The index preserves display order. Only scenario files establish existence.
    final ordered = <String, File>{};
    final files = <String, File>{};
    await for (final entity in _files.list(followLinks: false)) {
      if (entity is File && entity.path.endsWith('.json')) {
        final name = entity.uri.pathSegments.last;
        files[name.substring(0, name.length - 5)] = entity;
      }
    }
    try {
      if (await _metadata.exists()) {
        final entries = jsonDecode(await _metadata.readAsString());
        if (entries is List) {
          for (final entry in entries.whereType<Map>()) {
            final id = entry['id'];
            final file = files.remove(id);
            if (id is String && file != null) ordered[id] = file;
          }
        }
      }
    } on FormatException catch (error) {
      debugPrint('Invalid scenario index: $error');
    } on FileSystemException catch (error) {
      debugPrint('Unreadable scenario index: $error');
    }
    ordered.addAll(files);
    _headers.clear();
    for (final entry in ordered.entries) {
      try {
        _headers[entry.key] = (await _loadFile(entry.value, entry.key)).header;
      } on FormatException catch (error) {
        debugPrint('Skipping invalid scenario ${entry.key}: $error');
      }
    }
  }

  File _file(String id) {
    if (id.isEmpty || id.contains('/') || id.contains('\\')) {
      throw ArgumentError.value(id, 'id');
    }
    return File('${_files.path}/$id.json');
  }

  Future<ScenarioModel> createScenario() async {
    await initialize();
    // Unsaved drafts need no repository state.
    while (true) {
      final id = List.generate(
        16,
        (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
      ).join();
      if (!await _file(id).exists()) return ScenarioModel(id: id);
    }
  }

  Future<List<ScenarioHeader>> getAllHeaders() async {
    await initialize();
    return List.unmodifiable(_headers.values);
  }

  Future<ScenarioModel> loadScenario(String id) async {
    await initialize();
    return _loadFile(_file(id), id);
  }

  Future<ScenarioModel> _loadFile(File file, String id) async {
    final data = jsonDecode(await file.readAsString());
    try {
      final model = ScenarioModel.fromJson(data);
      if (model.id != id || model.shotsCount == 0) {
        throw FormatException('Invalid scenario ID or empty shot list');
      }
      return model;
    } on TypeError catch (error) {
      throw FormatException('Invalid scenario fields: $error');
    }
  }

  Future<void> saveScenario(ScenarioModel scenario) async {
    final content = jsonEncode(scenario.toJson());
    final header = scenario.header;
    await _mutate(() async {
      await _replace(_file(header.id), content);
      _headers[header.id] = header;
    });
  }

  Future<void> deleteScenario(String id) => _mutate(() async {
    final file = _file(id);
    if (await file.exists()) await file.delete();
    _headers.remove(id);
  });

  // Serialize mutations without propagating one failed write to later callers.
  Future<void> _mutate(Future<void> Function() change) {
    final result = _writes.then((_) async {
      await initialize();
      await change();
      try {
        await _replace(_metadata, jsonEncode(_headers.values.toList()));
      } on FileSystemException catch (error) {
        // The scenario change is committed. A later write refreshes the cache.
        debugPrint('Could not update scenario index: $error');
      }
    });
    _writes = result.catchError((Object _) {});
    return result;
  }

  Future<void> _replace(File target, String content) async {
    final temp = File('${target.path}.${_random.nextInt(1 << 32)}.tmp');
    try {
      await temp.writeAsString(content, flush: true);
      await temp.rename(target.path);
    } finally {
      if (await temp.exists()) await temp.delete();
    }
  }
}

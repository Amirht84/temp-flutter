import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter/foundation.dart';

/// Drives the "connect to robot" flow shown in [DevicePickerSheet]
/// and reflected in [AppBarShell].
///
/// Unlike a simple "scan for the first robot and connect" flow,
/// this collects every nearby [BleDevice] the scan turns up so the
/// user can pick which one to connect to — mirroring
/// [BleRepository.scanForRobots], which now streams devices as
/// they're discovered instead of resolving a single one.
class AppShellViewModel extends ChangeNotifier {
  AppShellViewModel(BleRepository repo) : _repo = repo;

  final BleRepository _repo;

  StreamSubscription<BleDevice>? _scanSubscription;
  StreamSubscription<bool>? _connectionSubscription;

  int _scanGeneration = 0;
  Future<void> _stopping = Future.value();

  final List<BleDevice> _devices = [];

  /// Devices discovered by the most recent scan, in discovery order.
  List<BleDevice> get devices => List.unmodifiable(_devices);

  bool isScanning = false;
  bool isConnecting = false;
  bool isConnected = false;

  /// Human-readable description of the last failure, if any.
  String? errorMessage;

  /// Starts (or restarts) a scan for nearby robots, clearing any
  /// previously discovered devices first.
  Future<void> startScan() async {
    final generation = ++_scanGeneration;
    bool stale() => generation != _scanGeneration;

    try {
      await _stopping;
      if (stale()) return;
      await _scanSubscription?.cancel();
      if (stale()) return;
      _devices.clear();
      errorMessage = null;
      isScanning = true;
      notifyListeners();

      final ready = await _repo.ensurePermissionsAndBluetooth();
      if (stale()) return;
      if (!ready) {
        isScanning = false;
        errorMessage =
            'Bluetooth is off or permissions were denied. Enable Bluetooth '
            'and grant the requested permissions, then try again.';
        notifyListeners();
        return;
      }

      _scanSubscription = _repo.scanForRobots().listen(
        (device) {
          if (stale()) return;
          final index = _devices.indexWhere((d) => d.id == device.id);
          if (index >= 0) {
            _devices[index] = device;
          } else {
            _devices.add(device);
          }
          notifyListeners();
        },
        onError: (Object error) {
          if (!stale()) _scanFailed(error);
        },
        onDone: () {
          if (stale()) return;
          isScanning = false;
          notifyListeners();
        },
        cancelOnError: true,
      );
    } catch (error) {
      if (!stale()) _scanFailed(error);
    }
  }

  void _scanFailed(Object error) {
    isScanning = false;
    errorMessage = 'Scan failed: $error';
    notifyListeners();
  }

  Future<void> stopScan() {
    final generation = ++_scanGeneration;
    final subscription = _scanSubscription;
    _scanSubscription = null;
    return _stopping = _stopping.then((_) async {
      try {
        await subscription?.cancel();
        await _repo.stopScan();
      } catch (error) {
        if (generation == _scanGeneration) _scanFailed(error);
        return;
      }
      if (generation == _scanGeneration && isScanning) {
        isScanning = false;
        notifyListeners();
      }
    });
  }

  /// Connects to a specific device the user picked from the list.
  Future<void> connectToDevice(BleDevice device) async {
    await stopScan();

    isConnecting = true;
    errorMessage = null;
    notifyListeners();

    await _connectionSubscription?.cancel();
    _connectionSubscription = _repo.connectionStream.listen((connected) {
      isConnected = connected;
      isConnecting = false;
      notifyListeners();
    });

    try {
      await _repo.connectToRobot(device);
    } catch (error) {
      isConnecting = false;
      isConnected = false;
      errorMessage = 'Could not connect to ${device.name}: $error';
      notifyListeners();
    }
  }

  Future<void> disconnect() async {
    if (!isConnected) return;
    await _repo.disconnectFromRobot();
    isConnected = false;
    notifyListeners();
  }

  @override
  void dispose() {
    ++_scanGeneration;
    _scanSubscription?.cancel();
    _connectionSubscription?.cancel();
    super.dispose();
  }
}

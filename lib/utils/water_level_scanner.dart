import 'dart:async';
import 'dart:io';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

import 'water_level_spec.dart';

/// A single parsed water-level reading from an advertisement.
class WaterLevelReading {
  final int percent;     // 0..100
  final int rssi;        // dBm
  final String deviceId; // MAC/identifier
  final String? name;    // advertised/platform name if present
  final DateTime ts;

  const WaterLevelReading({
    required this.percent,
    required this.rssi,
    required this.deviceId,
    required this.ts,
    this.name,
  });
}

/// Scans for advertising frames containing Softland (0x01D9) manufacturer data,
/// validates payload length/range, extracts the level code from index 3,
/// converts to percentage (0/25/50/75/100), and applies median smoothing.
/// No BLE connection is used.
///
/// NOTE: flutter_blue_plus typically provides manufacturerData values WITHOUT the
/// 2-byte company id, so you may see [reserved, level] (len>=2). We support both forms.
class WaterLevelScanner {
  static const _smoothWindow = 5; // median over last 5 samples
  final _readingsCtl = StreamController<WaterLevelReading>.broadcast();
  Stream<WaterLevelReading> get readings => _readingsCtl.stream;

  bool _isScanning = false;
  final List<int> _recent = [];

  StreamSubscription<List<ScanResult>>? _scanSub;
  StreamSubscription<bool>? _stateSub;

  Future<void> start() async {
    await _ensureReady();
    if (_isScanning) return;
    _isScanning = true;

    _scanSub = FlutterBluePlus.scanResults.listen(_onScanResults);
    _stateSub = FlutterBluePlus.isScanning.listen((_) {});

    await FlutterBluePlus.startScan(timeout: const Duration(seconds: 12));
  }

  Future<void> stop() async {
    if (!_isScanning) return;
    try { await FlutterBluePlus.stopScan(); } catch (_) {}
    await _scanSub?.cancel();
    await _stateSub?.cancel();
    _scanSub = null;
    _stateSub = null;
    _isScanning = false;
    _recent.clear();
  }

  Future<void> _ensureReady() async {
    if (Platform.isAndroid) {
      final st = await FlutterBluePlus.adapterState.first;
      if (st != BluetoothAdapterState.on) {
        try { await FlutterBluePlus.turnOn(); } catch (_) {}
      }

      final statuses = await [
        Permission.bluetoothScan,
        Permission.bluetoothConnect,
        Permission.locationWhenInUse,
      ].request();

      if (statuses[Permission.locationWhenInUse]?.isGranted != true) {
        await openAppSettings();
      }
      if (!(await Geolocator.isLocationServiceEnabled())) {
        await Geolocator.openLocationSettings();
      }
    }
  }

  void _onScanResults(List<ScanResult> results) {
    for (final r in results) {
      final md = r.advertisementData.manufacturerData;
      if (!md.containsKey(WaterLevelSpec.manufacturerIdSoftland)) continue;

      final bytes = md[WaterLevelSpec.manufacturerIdSoftland]!;
      int? levelCode;

      if (bytes.length >= 4) {
        // [0..1]=companyId, [2]=reserved, [3]=level
        levelCode = bytes[3];
      } else if (bytes.length >= 2) {
        // Most platforms: value excludes companyId → [reserved, level]
        levelCode = bytes[1];
      } else {
        // Too short per spec; skip
        continue;
      }

      final percent = WaterLevelSpec.levelCodeToPercent(levelCode);
      if (percent == null) continue; // outside 0x01..0x05

      // median smoothing
      _recent.add(percent);
      if (_recent.length > _smoothWindow) _recent.removeAt(0);
      final sorted = [..._recent]..sort();
      final smoothed = sorted[sorted.length ~/ 2];

      final name = (r.advertisementData.advName ?? '').isNotEmpty
          ? r.advertisementData.advName
          : (r.device.platformName.isNotEmpty ? r.device.platformName : null);

      _readingsCtl.add(
        WaterLevelReading(
          percent: smoothed,
          rssi: r.rssi,
          deviceId: r.device.remoteId.str,
          ts: DateTime.now(),
          name: name,
        ),
      );

      // One good reading per batch is enough; new frames arrive continuously
      break;
    }
  }

  void dispose() {
    _readingsCtl.close();
  }
}

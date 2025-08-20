// lib/ui/device_scan_screen.dart
import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:geolocator/geolocator.dart';

class DeviceScanScreen extends StatefulWidget {
  const DeviceScanScreen({super.key});
  @override
  State<DeviceScanScreen> createState() => _DeviceScanScreenState();
}

class _DeviceScanScreenState extends State<DeviceScanScreen> {
  final Map<String, ScanResult> _latestById = {};
  bool _isScanning = false;
  bool _scanInFlight = false; // debounce guard

  StreamSubscription<List<ScanResult>>? _scanSub;
  StreamSubscription<bool>? _scanStateSub;

  @override
  void initState() {
    super.initState();

    _scanSub = FlutterBluePlus.scanResults.listen((results) {
      if (!mounted) return;
      for (final r in results) {
        _latestById[r.device.remoteId.str] = r;
      }
      setState(() {}); // redraw
    });

    _scanStateSub = FlutterBluePlus.isScanning.listen((s) {
      if (!mounted) return;
      setState(() => _isScanning = s);
    });

    Future.microtask(() async {
      await _ensureReady();
      await _startScanSafely();
    });
  }

  Future<void> _ensureReady() async {
    if (Platform.isAndroid) {
      // Runtime permissions
      await [
        Permission.bluetoothScan,
        Permission.bluetoothConnect,
        Permission.locationWhenInUse,
      ].request();

      // Some OEMs need GPS ON for scan results
      if (!(await Geolocator.isLocationServiceEnabled())) {
        await Geolocator.openLocationSettings();
      }
    }
  }

  /// Waits for adapter to be ON; prompts user if needed.
  Future<bool> _ensureBluetoothOn({Duration timeout = const Duration(seconds: 8)}) async {
    BluetoothAdapterState state;
    try {
      state = await FlutterBluePlus.adapterState.first;
    } catch (_) {
      // If the plugin isn't initialized yet, try again shortly
      await Future.delayed(const Duration(milliseconds: 200));
      try {
        state = await FlutterBluePlus.adapterState.first;
      } catch (e) {
        debugPrint('adapterState error: $e');
        return false;
      }
    }

    if (state == BluetoothAdapterState.on) return true;

    // Prompt user to turn it on (shows system UI on Android)
    try { await FlutterBluePlus.turnOn(); } catch (_) {}

    // Wait until it becomes ON, or timeout
    final completer = Completer<bool>();
    late final StreamSubscription sub;
    final timer = Timer(timeout, () {
      sub.cancel();
      if (!completer.isCompleted) completer.complete(false);
    });

    sub = FlutterBluePlus.adapterState.listen((s) {
      if (s == BluetoothAdapterState.on && !completer.isCompleted) {
        timer.cancel();
        sub.cancel();
        completer.complete(true);
      }
    });

    // Also check once immediately after prompting
    final now = await FlutterBluePlus.adapterState.first;
    if (now == BluetoothAdapterState.on) {
      timer.cancel();
      sub.cancel();
      return true;
    }

    return completer.future;
  }

  Future<void> _startScanSafely() async {
    if (_scanInFlight || _isScanning) return;
    _scanInFlight = true;

    try {
      final on = await _ensureBluetoothOn();
      if (!on) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Bluetooth is off. Please turn it on to scan.')),
        );
        return;
      }

      _latestById.clear();
      await FlutterBluePlus.startScan(timeout: const Duration(seconds: 12));
    } on PlatformException catch (e) {
      // Graceful: show reason, don’t crash
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Scan failed: ${e.message ?? e.code}')),
      );
      debugPrint('startScan platform error: $e');
    } catch (e) {
      debugPrint('startScan error: $e');
    } finally {
      _scanInFlight = false;
    }
  }

  @override
  void dispose() {
    // Stop scanning & cancel listeners to avoid setState after dispose
    FlutterBluePlus.stopScan();
    _scanSub?.cancel();
    _scanStateSub?.cancel();
    super.dispose();
  }

  String _bestName(ScanResult r) {
    final adv = (r.advertisementData.advName ?? '').trim();
    if (adv.isNotEmpty) return adv;
    final plat = r.device.platformName.trim();
    if (plat.isNotEmpty) return plat;
    return r.device.remoteId.str;
  }

  @override
  Widget build(BuildContext context) {
    final devices = _latestById.values.toList()
      ..sort((a, b) => b.rssi.compareTo(a.rssi));

    return Scaffold(
      appBar: AppBar(
        title: const Text('All BLE Devices', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.green,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _isScanning ? null : _startScanSafely,
            tooltip: 'Rescan',
          )
        ],
      ),
      body: devices.isEmpty
          ? Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Text(
            _isScanning
                ? 'Scanning…\n\nTip: turn on Bluetooth.\n(And enable Location/GPS on Android.)'
                : 'No devices found. Tap refresh to rescan.',
            textAlign: TextAlign.center,
          ),
        ),
      )
          : ListView.builder(
        itemCount: devices.length,
        itemBuilder: (context, i) => _tile(devices[i]),
      ),
    );
  }

  Widget _tile(ScanResult r) {
    final name = _bestName(r);
    final id = r.device.remoteId.str;
    final rssi = r.rssi;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      elevation: 1.5,
      child: ListTile(
        leading: const Icon(Icons.bluetooth),
        title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(id, style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 2),
            Text('RSSI: $rssi dBm'),
          ],
        ),
        onTap: () {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Device: $name\n$id\nRSSI: $rssi dBm')),
          );
        },
      ),
    );
  }
}

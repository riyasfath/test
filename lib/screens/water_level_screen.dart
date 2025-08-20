import 'package:flutter/material.dart';
import 'package:watelevel/utils/water_level_scanner.dart';

/// Original screen: shows live Water Level % from advertising (no connection).
class WaterLevelScreen extends StatefulWidget {
  const WaterLevelScreen({super.key});
  @override
  State<WaterLevelScreen> createState() => _WaterLevelScreenState();
}

class _WaterLevelScreenState extends State<WaterLevelScreen> with WidgetsBindingObserver {
  final _scanner = WaterLevelScanner();
  WaterLevelReading? _last;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    _scanner.readings.listen((r) => setState(() => _last = r));
    _scanner.start(); // start scanning immediately
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _scanner.stop();
    } else if (state == AppLifecycleState.resumed) {
      _scanner.start();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scanner.stop();
    _scanner.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = _last;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Water Level', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.green,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () => _scanner.start(),
            tooltip: 'Rescan',
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: r == null ? _buildEmpty() : _buildReading(r),
      ),
    );
  }

  Widget _buildEmpty() {
    return const Center(
      child: Text(
        'Scanning for Water Level Sensor…\nEnsure Bluetooth is ON and (on Android) GPS is enabled.',
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildReading(WaterLevelReading r) {
    final progress = (r.percent / 100).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: 8),
        Text(r.name ?? 'Water Level Sensor Transmitter', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 2),
        Text(r.deviceId, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 24),
        Text('${r.percent}%', style: Theme.of(context).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(minHeight: 14, value: progress),
        ),
        const SizedBox(height: 12),
        Text('RSSI: ${r.rssi} dBm'),
        const SizedBox(height: 4),
        Text('Last update: ${r.ts.toLocal()}'),
        const Spacer(),
        Card(
          elevation: 0,
          color: Colors.green.withOpacity(0.08),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: const Padding(
            padding: EdgeInsets.all(12),
            child: Text(
              'Parsed from BLE advertising manufacturer data.\nNo connection required.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

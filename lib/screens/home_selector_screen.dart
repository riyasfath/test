import 'package:flutter/material.dart';
import 'device_scan_screen.dart';
import 'water_level_screen.dart';

/// Simple chooser screen with two buttons:
/// 1) Original (Water Level) - reads manufacturer data to show %
/// 2) Check Devices - shows all BLE devices nearby
class HomeSelectorScreen extends StatelessWidget {
  const HomeSelectorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('BLE HOME', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.green,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Spacer(),
            ElevatedButton.icon(
              icon: const Icon(Icons.water_drop),
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const WaterLevelScreen()),
              ),
              label: const Text('Original • Water Level', style: TextStyle(fontSize: 18)),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              icon: const Icon(Icons.bluetooth_searching),
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DeviceScanScreen()),
              ),
              label: const Text('Check Devices • Show All BLE', style: TextStyle(fontSize: 18)),
            ),
            const Spacer(),
            const Text(
              'Tip: On Android, ensure Bluetooth and GPS (Location) are ON for scanning.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// Protocol constants for the Water Level Sensor Transmitter.
///
/// - Manufacturer ID (Softland): 0x01D9 (little-endian inside ADV bytes)
/// - Manufacturer payload layout (4 bytes total):
///     [0..1] = Company ID (Softland)
///     [2]    = Reserved (future: battery/health/etc.)
///     [3]    = Level code (0x01..0x05) -> 0/25/50/75/100%
/// - No GATT connection required; data lives in advertising frames.
class WaterLevelSpec {
  static const int manufacturerIdSoftland = 0x01D9;

  /// Map level codes to percentage; null for invalid/out-of-range values.
  static int? levelCodeToPercent(int code) {
    switch (code) {
      case 0x01: return 0;
      case 0x02: return 25;
      case 0x03: return 50;
      case 0x04: return 75;
      case 0x05: return 100;
      default:   return null;
    }
  }
}

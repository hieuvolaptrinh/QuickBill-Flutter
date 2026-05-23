import 'package:flutter_blue_plus/flutter_blue_plus.dart';

/// Service gửi dữ liệu in qua BLE characteristic
class PrinterService {
  /// Kích thước mỗi chunk gửi (bytes)
  /// ⚠️ Có thể cần thay đổi theo model máy in (thường 100-512)
  static const int defaultChunkSize = 100;

  /// Delay giữa các chunk (ms)
  /// ⚠️ Có thể cần thay đổi nếu máy in bị miss data
  static const int defaultDelayMs = 20;

  /// Gửi dữ liệu bytes tới máy in, tự chia chunk
  static Future<void> printBytes(
    BluetoothCharacteristic characteristic,
    List<int> data, {
    int chunkSize = defaultChunkSize,
    int delayMs = defaultDelayMs,
  }) async {
    // Chia data thành từng chunk nhỏ
    for (int offset = 0; offset < data.length; offset += chunkSize) {
      final end =
          (offset + chunkSize > data.length) ? data.length : offset + chunkSize;
      final chunk = data.sublist(offset, end);

      // Gửi chunk, ưu tiên writeWithoutResponse cho tốc độ
      final withoutResponse =
          characteristic.properties.writeWithoutResponse;
      await characteristic.write(chunk, withoutResponse: withoutResponse);

      // Delay nhỏ để máy in xử lý kịp
      if (offset + chunkSize < data.length) {
        await Future.delayed(Duration(milliseconds: delayMs));
      }
    }
  }
}

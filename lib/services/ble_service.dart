import 'dart:async';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

/// Service quản lý kết nối Bluetooth Low Energy
class BleService {
  BluetoothDevice? _connectedDevice;
  BluetoothCharacteristic? _writeCharacteristic;
  StreamSubscription<BluetoothConnectionState>? _connectionSubscription;

  BluetoothDevice? get connectedDevice => _connectedDevice;
  BluetoothCharacteristic? get writeCharacteristic => _writeCharacteristic;
  bool get isConnected => _connectedDevice != null && _writeCharacteristic != null;

  /// Bắt đầu quét thiết bị BLE (timeout 10 giây)
  Future<void> startScan({Duration timeout = const Duration(seconds: 10)}) async {
    // Dừng scan cũ nếu đang chạy
    await FlutterBluePlus.stopScan();
    await FlutterBluePlus.startScan(
      timeout: timeout,
      androidUsesFineLocation: true,
    );
  }

  /// Dừng quét
  Future<void> stopScan() async {
    await FlutterBluePlus.stopScan();
  }

  /// Stream kết quả scan
  Stream<List<ScanResult>> get scanResults => FlutterBluePlus.scanResults;

  /// Stream trạng thái scanning
  Stream<bool> get isScanning => FlutterBluePlus.isScanning;

  /// Kết nối tới thiết bị BLE và tìm characteristic ghi được
  Future<void> connect(BluetoothDevice device) async {
    try {
      await device.connect(timeout: const Duration(seconds: 10));
      _connectedDevice = device;

      // Lắng nghe trạng thái kết nối
      _connectionSubscription?.cancel();
      _connectionSubscription = device.connectionState.listen((state) {
        if (state == BluetoothConnectionState.disconnected) {
          _connectedDevice = null;
          _writeCharacteristic = null;
        }
      });

      // Discover services và tìm characteristic write
      List<BluetoothService> services = await device.discoverServices();
      for (var service in services) {
        for (var char in service.characteristics) {
          if (char.properties.write || char.properties.writeWithoutResponse) {
            _writeCharacteristic = char;
            return;
          }
        }
      }

      // Không tìm thấy characteristic ghi được
      if (_writeCharacteristic == null) {
        throw Exception('Không tìm thấy characteristic để ghi dữ liệu');
      }
    } catch (e) {
      await disconnect();
      rethrow;
    }
  }

  /// Ngắt kết nối
  Future<void> disconnect() async {
    _connectionSubscription?.cancel();
    try {
      await _connectedDevice?.disconnect();
    } catch (_) {}
    _connectedDevice = null;
    _writeCharacteristic = null;
  }

  /// Giải phóng tài nguyên
  void dispose() {
    _connectionSubscription?.cancel();
    disconnect();
  }
}

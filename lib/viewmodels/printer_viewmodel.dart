import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../models/bill_item.dart';
import '../services/ble_service.dart';
import '../services/printer_service.dart';
import '../services/escpos_builder.dart';

/// Trạng thái kết nối máy in
enum PrinterStatus {
  disconnected, // Chưa kết nối
  scanning, // Đang tìm thiết bị
  connecting, // Đang kết nối
  connected, // Đã kết nối
  printing, // Đang in
  error, // Lỗi
}

/// ViewModel quản lý kết nối BLE và in bill
class PrinterViewModel extends ChangeNotifier {
  final BleService _bleService = BleService();

  PrinterStatus _status = PrinterStatus.disconnected;
  String _statusMessage = 'Chưa kết nối máy in';
  List<ScanResult> _scanResults = [];
  StreamSubscription<List<ScanResult>>? _scanSubscription;
  StreamSubscription<bool>? _scanningSubscription;

  PrinterStatus get status => _status;
  String get statusMessage => _statusMessage;
  List<ScanResult> get scanResults => _scanResults;
  bool get isConnected => _status == PrinterStatus.connected;
  String? get connectedDeviceName =>
      _bleService.connectedDevice?.platformName.isNotEmpty == true
          ? _bleService.connectedDevice!.platformName
          : _bleService.connectedDevice?.remoteId.str;

  /// Bắt đầu quét thiết bị BLE
  Future<void> startScan() async {
    try {
      _status = PrinterStatus.scanning;
      _statusMessage = 'Đang tìm thiết bị...';
      _scanResults = [];
      notifyListeners();

      // Lắng nghe kết quả scan
      _scanSubscription?.cancel();
      _scanSubscription = _bleService.scanResults.listen((results) {
        // Lọc chỉ hiển thị thiết bị có tên
        _scanResults = results
            .where((r) =>
                r.device.platformName.isNotEmpty ||
                r.advertisementData.advName.isNotEmpty)
            .toList();
        notifyListeners();
      });

      // Lắng nghe trạng thái scanning
      _scanningSubscription?.cancel();
      _scanningSubscription = _bleService.isScanning.listen((scanning) {
        if (!scanning && _status == PrinterStatus.scanning) {
          _status = PrinterStatus.disconnected;
          _statusMessage = 'Quét xong. Chọn thiết bị để kết nối.';
          notifyListeners();
        }
      });

      await _bleService.startScan();
    } catch (e) {
      _status = PrinterStatus.error;
      _statusMessage = 'Lỗi quét: $e';
      notifyListeners();
    }
  }

  /// Dừng quét
  Future<void> stopScan() async {
    await _bleService.stopScan();
    _scanSubscription?.cancel();
  }

  /// Kết nối tới thiết bị BLE
  Future<void> connectToDevice(BluetoothDevice device) async {
    try {
      _status = PrinterStatus.connecting;
      _statusMessage = 'Đang kết nối ${device.platformName}...';
      notifyListeners();

      await _bleService.stopScan();
      await _bleService.connect(device);

      _status = PrinterStatus.connected;
      _statusMessage = 'Đã kết nối: ${device.platformName}';
      notifyListeners();
    } catch (e) {
      _status = PrinterStatus.error;
      _statusMessage = 'Lỗi kết nối: $e';
      notifyListeners();
    }
  }

  /// Ngắt kết nối
  Future<void> disconnect() async {
    await _bleService.disconnect();
    _status = PrinterStatus.disconnected;
    _statusMessage = 'Đã ngắt kết nối';
    notifyListeners();
  }

  /// In bill
  Future<bool> printBill(List<BillItem> items) async {
    if (!_bleService.isConnected || _bleService.writeCharacteristic == null) {
      _statusMessage = 'Chưa kết nối máy in!';
      _status = PrinterStatus.error;
      notifyListeners();
      return false;
    }

    try {
      _status = PrinterStatus.printing;
      _statusMessage = 'Đang in...';
      notifyListeners();

      // Build ESC/POS data
      final bytes = await EscPosBuilder.buildBill(items);

      // Gửi qua BLE
      await PrinterService.printBytes(
        _bleService.writeCharacteristic!,
        bytes,
      );

      _status = PrinterStatus.connected;
      _statusMessage = 'In thành công!';
      notifyListeners();
      return true;
    } catch (e) {
      _status = PrinterStatus.error;
      _statusMessage = 'Lỗi in: $e';
      notifyListeners();
      return false;
    }
  }

  @override
  void dispose() {
    _scanSubscription?.cancel();
    _scanningSubscription?.cancel();
    _bleService.dispose();
    super.dispose();
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/printer_viewmodel.dart';

/// Widget hiển thị trạng thái kết nối máy in
class PrinterStatusWidget extends StatelessWidget {
  const PrinterStatusWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<PrinterViewModel>(
      builder: (context, vm, _) {
        final (icon, color, label) = _statusConfig(vm.status);

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color.withValues(alpha: 0.4)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Animated icon cho trạng thái scanning/printing
              if (vm.status == PrinterStatus.scanning ||
                  vm.status == PrinterStatus.printing ||
                  vm.status == PrinterStatus.connecting)
                SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: color,
                  ),
                )
              else
                Icon(icon, size: 14, color: color),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  (IconData, Color, String) _statusConfig(PrinterStatus status) {
    switch (status) {
      case PrinterStatus.disconnected:
        return (Icons.bluetooth_disabled, Colors.grey, 'Chưa kết nối');
      case PrinterStatus.scanning:
        return (Icons.bluetooth_searching, Colors.blue, 'Đang tìm...');
      case PrinterStatus.connecting:
        return (Icons.bluetooth_connected, Colors.orange, 'Đang kết nối...');
      case PrinterStatus.connected:
        return (Icons.bluetooth_connected, Colors.green, 'Đã kết nối');
      case PrinterStatus.printing:
        return (Icons.print, Colors.blue, 'Đang in...');
      case PrinterStatus.error:
        return (Icons.error_outline, Colors.red, 'Lỗi');
    }
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/bill_viewmodel.dart';
import '../viewmodels/printer_viewmodel.dart';
import '../widgets/bill_item_card.dart';
import '../widgets/printer_status_widget.dart';
import 'preview_screen.dart';

/// Màn hình chính: nhập liệu hóa đơn + điều khiển in
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        title: const Text(
          'QuickBill',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20),
        ),
        centerTitle: false,
        actions: [
          // Trạng thái máy in
          const Padding(
            padding: EdgeInsets.only(right: 8),
            child: PrinterStatusWidget(),
          ),
          // Nút kết nối BLE
          Consumer<PrinterViewModel>(
            builder: (context, printerVm, _) {
              return IconButton(
                onPressed: printerVm.status == PrinterStatus.scanning
                    ? null
                    : () => _showBluetoothDialog(context),
                icon: Icon(
                  printerVm.isConnected
                      ? Icons.bluetooth_connected
                      : Icons.bluetooth,
                  color: printerVm.isConnected
                      ? Colors.green
                      : theme.colorScheme.onSurface,
                ),
                tooltip: 'Kết nối máy in',
              );
            },
          ),
        ],
      ),
      body: Consumer<BillViewModel>(
        builder: (context, billVm, _) {
          return Column(
            children: [
              // ── Danh sách items ──
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.only(top: 8, bottom: 100),
                  itemCount: billVm.items.length,
                  itemBuilder: (context, index) {
                    return BillItemCard(
                      item: billVm.items[index],
                      index: index,
                      onRemove: () => billVm.removeItem(index),
                      onChanged: () => billVm.refreshTotals(),
                    );
                  },
                ),
              ),

              // ── Bottom Bar: Tổng + Nút bấm ──
              _buildBottomBar(context, billVm),
            ],
          );
        },
      ),
      // FAB thêm dòng
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.read<BillViewModel>().addItem(),
        tooltip: 'Thêm dòng',
        child: const Icon(Icons.add),
      ),
    );
  }

  /// Bottom bar hiển thị tổng tiền + các nút hành động
  Widget _buildBottomBar(BuildContext context, BillViewModel billVm) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Tổng tiền
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${billVm.validItemCount} món · ${billVm.totalQuantity} SL',
                  style: TextStyle(
                    fontSize: 13,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  _formatCurrency(billVm.totalAmount),
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            // Nút hành động
            Row(
              children: [
                // Xem trước
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: billVm.validItemCount > 0
                        ? () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const PreviewScreen(),
                              ),
                            )
                        : null,
                    icon: const Icon(Icons.receipt_long, size: 18),
                    label: const Text('Xem trước'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                // In bill
                Expanded(
                  flex: 2,
                  child: Consumer<PrinterViewModel>(
                    builder: (context, pVm, _) {
                      final canPrint =
                          pVm.isConnected && billVm.validItemCount > 0;
                      return FilledButton.icon(
                        onPressed: canPrint
                            ? () => _handlePrint(context, billVm, pVm)
                            : null,
                        icon: pVm.status == PrinterStatus.printing
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.print, size: 18),
                        label: Text(pVm.status == PrinterStatus.printing
                            ? 'Đang in...'
                            : 'In bill'),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Xử lý in bill
  Future<void> _handlePrint(
    BuildContext context,
    BillViewModel billVm,
    PrinterViewModel printerVm,
  ) async {
    final success = await printerVm.printBill(billVm.items);

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success ? '✅ In thành công!' : '❌ ${printerVm.statusMessage}',
        ),
        backgroundColor: success ? Colors.green : Colors.red,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  /// Dialog quét + chọn thiết bị BLE
  void _showBluetoothDialog(BuildContext context) {
    final printerVm = context.read<PrinterViewModel>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        // Bắt đầu quét khi mở dialog
        printerVm.startScan();

        return ChangeNotifierProvider.value(
          value: printerVm,
          child: DraggableScrollableSheet(
            initialChildSize: 0.5,
            minChildSize: 0.3,
            maxChildSize: 0.8,
            expand: false,
            builder: (_, scrollController) {
              return Consumer<PrinterViewModel>(
                builder: (ctx, vm, _) {
                  return Column(
                    children: [
                      // Handle bar
                      Container(
                        margin: const EdgeInsets.only(top: 8),
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      // Header
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Chọn máy in',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (vm.isConnected)
                              TextButton.icon(
                                onPressed: () {
                                  vm.disconnect();
                                },
                                icon: const Icon(Icons.link_off, size: 16),
                                label: const Text('Ngắt'),
                                style: TextButton.styleFrom(
                                  foregroundColor: Colors.red,
                                ),
                              )
                            else if (vm.status != PrinterStatus.scanning)
                              TextButton.icon(
                                onPressed: () => vm.startScan(),
                                icon:
                                    const Icon(Icons.refresh, size: 16),
                                label: const Text('Quét lại'),
                              ),
                          ],
                        ),
                      ),
                      // Trạng thái
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          vm.statusMessage,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ),
                      const Divider(),
                      // Danh sách thiết bị
                      Expanded(
                        child: vm.scanResults.isEmpty
                            ? Center(
                                child: vm.status == PrinterStatus.scanning
                                    ? const Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          CircularProgressIndicator(),
                                          SizedBox(height: 16),
                                          Text('Đang tìm thiết bị...'),
                                        ],
                                      )
                                    : const Text(
                                        'Không tìm thấy thiết bị nào',
                                        style: TextStyle(color: Colors.grey),
                                      ),
                              )
                            : ListView.builder(
                                controller: scrollController,
                                itemCount: vm.scanResults.length,
                                itemBuilder: (_, index) {
                                  final result = vm.scanResults[index];
                                  final device = result.device;
                                  final name =
                                      device.platformName.isNotEmpty
                                          ? device.platformName
                                          : result.advertisementData.advName
                                                  .isNotEmpty
                                              ? result
                                                  .advertisementData.advName
                                              : device.remoteId.str;
                                  final isThisConnected =
                                      vm.isConnected &&
                                          vm.connectedDeviceName == name;

                                  return ListTile(
                                    leading: Icon(
                                      isThisConnected
                                          ? Icons.bluetooth_connected
                                          : Icons.bluetooth,
                                      color: isThisConnected
                                          ? Colors.green
                                          : Colors.blue,
                                    ),
                                    title: Text(
                                      name,
                                      style: TextStyle(
                                        fontWeight: isThisConnected
                                            ? FontWeight.w700
                                            : FontWeight.normal,
                                      ),
                                    ),
                                    subtitle: Text(
                                      'RSSI: ${result.rssi} dBm',
                                      style:
                                          const TextStyle(fontSize: 11),
                                    ),
                                    trailing: isThisConnected
                                        ? const Chip(
                                            label: Text('Đã kết nối',
                                                style: TextStyle(
                                                    fontSize: 11)),
                                            backgroundColor:
                                                Colors.greenAccent,
                                          )
                                        : vm.status ==
                                                PrinterStatus.connecting
                                            ? const SizedBox(
                                                width: 20,
                                                height: 20,
                                                child:
                                                    CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                ),
                                              )
                                            : null,
                                    onTap: isThisConnected
                                        ? null
                                        : () async {
                                            await vm
                                                .connectToDevice(device);
                                            if (ctx.mounted &&
                                                vm.isConnected) {
                                              Navigator.pop(ctx);
                                            }
                                          },
                                  );
                                },
                              ),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        );
      },
    ).whenComplete(() {
      printerVm.stopScan();
    });
  }

  String _formatCurrency(double amount) {
    if (amount == 0) return '0đ';
    String s = amount.toStringAsFixed(0);
    final buffer = StringBuffer();
    int count = 0;
    for (int i = s.length - 1; i >= 0; i--) {
      buffer.write(s[i]);
      count++;
      if (count % 3 == 0 && i > 0) buffer.write('.');
    }
    return '${buffer.toString().split('').reversed.join()}đ';
  }
}

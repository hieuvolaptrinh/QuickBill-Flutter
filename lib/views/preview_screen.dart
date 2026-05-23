import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/bill_viewmodel.dart';
import '../viewmodels/printer_viewmodel.dart';
import '../widgets/bill_preview_widget.dart';

/// Màn hình xem trước bill trước khi in
class PreviewScreen extends StatelessWidget {
  const PreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.grey.shade200,
      appBar: AppBar(
        title: const Text(
          'Xem trước hóa đơn',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        ),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Quay lại chỉnh sửa',
        ),
      ),
      body: Consumer<BillViewModel>(
        builder: (context, billVm, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            child: Center(
              child: BillPreviewWidget(items: billVm.items),
            ),
          );
        },
      ),
      // Bottom bar: nút In ngay
      bottomNavigationBar: Consumer2<BillViewModel, PrinterViewModel>(
        builder: (context, billVm, printerVm, _) {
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
              child: Row(
                children: [
                  // Quay lại chỉnh sửa
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.edit, size: 18),
                      label: const Text('Chỉnh sửa'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // In ngay
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      onPressed: printerVm.isConnected
                          ? () => _handlePrint(context, billVm, printerVm)
                          : null,
                      icon: printerVm.status == PrinterStatus.printing
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.print, size: 18),
                      label: Text(
                        printerVm.isConnected
                            ? (printerVm.status == PrinterStatus.printing
                                ? 'Đang in...'
                                : 'In ngay')
                            : 'Chưa kết nối máy in',
                        style: const TextStyle(fontSize: 14),
                      ),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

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
}

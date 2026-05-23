import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/bill_item.dart';

/// Card nhập liệu cho mỗi dòng hàng hóa
class BillItemCard extends StatelessWidget {
  final BillItem item;
  final int index;
  final VoidCallback onRemove;
  final VoidCallback onChanged;

  const BillItemCard({
    super.key,
    required this.item,
    required this.index,
    required this.onRemove,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 4, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Row 1: Số thứ tự + Tên + Nút xóa ──
            Row(
              children: [
                // Badge số thứ tự
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Tên món hàng
                Expanded(
                  child: TextField(
                    controller: item.nameController,
                    decoration: const InputDecoration(
                      hintText: 'Tên hàng hóa',
                      isDense: true,
                      border: OutlineInputBorder(),
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                    ),
                    style: const TextStyle(fontSize: 14),
                    textInputAction: TextInputAction.next,
                    onChanged: (_) => onChanged(),
                  ),
                ),
                // Nút xóa
                IconButton(
                  onPressed: onRemove,
                  icon: const Icon(Icons.close, size: 20),
                  color: Colors.red.shade400,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 36,
                    minHeight: 36,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // ── Row 2: Số lượng + Đơn giá + Thành tiền ──
            Row(
              children: [
                const SizedBox(width: 36), // spacer align với tên
                // Số lượng
                SizedBox(
                  width: 70,
                  child: TextField(
                    controller: item.quantityController,
                    decoration: const InputDecoration(
                      hintText: 'SL',
                      isDense: true,
                      border: OutlineInputBorder(),
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    style: const TextStyle(fontSize: 14),
                    textInputAction: TextInputAction.next,
                    onChanged: (_) => onChanged(),
                  ),
                ),
                const SizedBox(width: 8),
                const Text('×', style: TextStyle(fontSize: 16)),
                const SizedBox(width: 8),
                // Đơn giá
                Expanded(
                  child: TextField(
                    controller: item.priceController,
                    decoration: const InputDecoration(
                      hintText: 'Đơn giá',
                      isDense: true,
                      border: OutlineInputBorder(),
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    style: const TextStyle(fontSize: 14),
                    textInputAction: TextInputAction.done,
                    onChanged: (_) => onChanged(),
                  ),
                ),
                const SizedBox(width: 8),
                // Thành tiền
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _formatCurrency(item.totalPrice),
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatCurrency(double amount) {
    if (amount == 0) return '0đ';
    String s = amount.toStringAsFixed(0);
    // Thêm dấu chấm phân cách hàng nghìn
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

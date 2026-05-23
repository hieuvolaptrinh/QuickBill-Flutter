import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/bill_item.dart';

/// Widget hiển thị preview bill giống khổ giấy in nhiệt 80mm
class BillPreviewWidget extends StatelessWidget {
  final List<BillItem> items;

  const BillPreviewWidget({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat('#,###', 'vi_VN');
    final now = DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now());

    // Tính tổng
    int totalQty = 0;
    double totalAmount = 0;
    final validItems = <BillItem>[];
    for (var item in items) {
      if (item.isValid) {
        validItems.add(item);
        totalQty += item.quantity;
        totalAmount += item.totalPrice;
      }
    }

    return Container(
      width: 380, // Mô phỏng khổ 80mm
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // ── Header: Tên đại lý ──
          const Text(
            'ĐẠI LÝ MIỀN TÂY',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: Colors.black87,
              letterSpacing: 1,
            ),
          ),
          const Text(
            'Tình Glar',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),

          // ── Thông tin liên hệ ──
          const Text('SĐT: 0362118307',
              style: TextStyle(fontSize: 13, color: Colors.black87)),
          const Text('NH: VietinBank',
              style: TextStyle(fontSize: 13, color: Colors.black87)),
          const Text('CTK: Thái Văn Tình',
              style: TextStyle(fontSize: 13, color: Colors.black87)),
          const SizedBox(height: 4),
          const Text('Thôn Tươh Ktu - Xã Glar',
              style: TextStyle(fontSize: 12, color: Colors.black54)),
          const Text('Tỉnh Gia Lai',
              style: TextStyle(fontSize: 12, color: Colors.black54)),
          const SizedBox(height: 12),

          // ── QR Code ──
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Image.asset(
              'assets/images/QR.png',
              width: 160,
              height: 160,
              fit: BoxFit.contain,
              errorBuilder: (_, e, st) => Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(4),
                ),
                alignment: Alignment.center,
                child: const Text('[QR Code]',
                    style: TextStyle(color: Colors.grey)),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // ── Separator ──
          _buildSeparator(isDouble: true),
          const SizedBox(height: 8),

          // ── Ngày giờ ──
          const Text(
            'HÓA ĐƠN BÁN HÀNG',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Colors.black87,
            ),
          ),
          Text(
            now,
            style: const TextStyle(fontSize: 12, color: Colors.black54),
          ),
          const SizedBox(height: 8),
          _buildSeparator(isDouble: true),
          const SizedBox(height: 6),

          // ── Header bảng ──
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              children: const [
                Expanded(
                  flex: 5,
                  child: Text('Tên hàng',
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                          color: Colors.black87)),
                ),
                SizedBox(
                  width: 30,
                  child: Text('SL',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                          color: Colors.black87)),
                ),
                Expanded(
                  flex: 3,
                  child: Text('Thành tiền',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                          color: Colors.black87)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          _buildSeparator(),

          // ── Danh sách hàng ──
          ...validItems.map((item) => Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 3, horizontal: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 5,
                      child: Text(
                        item.name,
                        style: const TextStyle(
                            fontSize: 13, color: Colors.black87),
                      ),
                    ),
                    SizedBox(
                      width: 30,
                      child: Text(
                        item.quantity.toString(),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 13, color: Colors.black87),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(
                        '${formatter.format(item.totalPrice)}đ',
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                            fontSize: 13, color: Colors.black87),
                      ),
                    ),
                  ],
                ),
              )),

          const SizedBox(height: 4),
          _buildSeparator(),

          // ── Tổng số lượng ──
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Tổng số lượng:',
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87)),
                Text(totalQty.toString(),
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87)),
              ],
            ),
          ),

          _buildSeparator(isDouble: true),
          const SizedBox(height: 8),

          // ── Tổng tiền (nổi bật) ──
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black87,
              borderRadius: BorderRadius.circular(4),
            ),
            alignment: Alignment.center,
            child: Text(
              'TỔNG: ${formatter.format(totalAmount)}đ',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: 0.5,
              ),
            ),
          ),
          const SizedBox(height: 8),
          _buildSeparator(isDouble: true),

          // ── Lời cảm ơn ──
          const SizedBox(height: 12),
          const Text(
            'Cảm ơn quý khách!',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const Text(
            'Hẹn gặp lại!',
            style: TextStyle(
              fontSize: 13,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildSeparator({bool isDouble = false}) {
    return Container(
      width: 340,
      height: isDouble ? 2 : 1,
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: Colors.black26,
            width: isDouble ? 2 : 1,
          ),
        ),
      ),
    );
  }
}

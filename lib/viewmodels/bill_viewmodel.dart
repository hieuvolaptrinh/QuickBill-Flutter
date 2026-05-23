import 'package:flutter/material.dart';
import '../models/bill_item.dart';

/// ViewModel quản lý danh sách hàng hóa và tính toán tổng
class BillViewModel extends ChangeNotifier {
  final List<BillItem> _items = [];

  BillViewModel() {
    // Tạo sẵn 1 dòng hàng trống
    addItem();
  }

  List<BillItem> get items => List.unmodifiable(_items);

  /// Tổng số lượng
  int get totalQuantity {
    int sum = 0;
    for (var item in _items) {
      if (item.isValid) sum += item.quantity;
    }
    return sum;
  }

  /// Tổng tiền
  double get totalAmount {
    double sum = 0;
    for (var item in _items) {
      if (item.isValid) sum += item.totalPrice;
    }
    return sum;
  }

  /// Số dòng hàng hợp lệ
  int get validItemCount => _items.where((item) => item.isValid).length;

  /// Thêm dòng hàng mới
  void addItem() {
    _items.add(BillItem());
    notifyListeners();
  }

  /// Xóa dòng hàng theo index
  void removeItem(int index) {
    if (index >= 0 && index < _items.length) {
      _items[index].dispose();
      _items.removeAt(index);
      // Đảm bảo luôn có ít nhất 1 dòng
      if (_items.isEmpty) addItem();
      notifyListeners();
    }
  }

  /// Thông báo UI cập nhật (gọi khi user edit field)
  void refreshTotals() {
    notifyListeners();
  }

  /// Xóa toàn bộ và tạo bill mới
  void clearAll() {
    for (var item in _items) {
      item.dispose();
    }
    _items.clear();
    addItem();
    notifyListeners();
  }

  @override
  void dispose() {
    for (var item in _items) {
      item.dispose();
    }
    super.dispose();
  }
}

import 'package:flutter/material.dart';

/// Model đại diện cho một dòng hàng hóa trong hóa đơn
class BillItem {
  final TextEditingController nameController;
  final TextEditingController quantityController;
  final TextEditingController priceController;

  BillItem({
    String name = '',
    int quantity = 1,
    double price = 0,
  })  : nameController = TextEditingController(text: name),
        quantityController =
            TextEditingController(text: quantity > 0 ? quantity.toString() : ''),
        priceController =
            TextEditingController(text: price > 0 ? price.toStringAsFixed(0) : '');

  String get name => nameController.text.trim();

  int get quantity => int.tryParse(quantityController.text.trim()) ?? 0;

  double get unitPrice =>
      double.tryParse(priceController.text.trim().replaceAll(',', '')) ?? 0;

  double get totalPrice => quantity * _parsedPrice;

  /// Parse giá từ controller (hỗ trợ cả dấu phẩy)
  double get _parsedPrice =>
      double.tryParse(priceController.text.trim().replaceAll(',', '')) ?? 0;

  /// Kiểm tra dòng hàng có hợp lệ không
  bool get isValid => name.isNotEmpty && quantity > 0 && _parsedPrice > 0;

  /// Giải phóng controllers
  void dispose() {
    nameController.dispose();
    quantityController.dispose();
    priceController.dispose();
  }
}

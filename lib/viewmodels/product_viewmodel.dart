import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/product_service.dart';

/// ViewModel quản lý state cho danh sách sản phẩm
class ProductViewModel extends ChangeNotifier {
  final ProductService _service = ProductService();

  List<Product> _products = [];
  List<Product> _searchResults = [];
  bool _isLoading = false;
  String? _error;

  List<Product> get products => List.unmodifiable(_products);
  List<Product> get searchResults => List.unmodifiable(_searchResults);
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Load toàn bộ sản phẩm từ database
  Future<void> loadProducts() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _products = await _service.getAll();
    } catch (e) {
      _error = 'Lỗi tải sản phẩm: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Tìm kiếm sản phẩm (cho autocomplete)
  Future<List<Product>> searchProducts(String query) async {
    try {
      _searchResults = await _service.search(query);
      return _searchResults;
    } catch (e) {
      _error = 'Lỗi tìm kiếm: $e';
      return [];
    }
  }

  /// Thêm sản phẩm mới
  Future<bool> addProduct(Product product) async {
    try {
      _error = null;
      final newProduct = await _service.insert(product);
      _products.add(newProduct);
      // Sắp xếp lại theo tên
      _products.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Lỗi thêm sản phẩm: $e';
      notifyListeners();
      return false;
    }
  }

  /// Cập nhật sản phẩm
  Future<bool> updateProduct(Product product) async {
    try {
      _error = null;
      final updated = await _service.update(product);
      final index = _products.indexWhere((p) => p.id == product.id);
      if (index != -1) {
        _products[index] = updated;
      }
      _products.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Lỗi cập nhật: $e';
      notifyListeners();
      return false;
    }
  }

  /// Xóa sản phẩm
  Future<bool> deleteProduct(int id) async {
    try {
      _error = null;
      await _service.delete(id);
      _products.removeWhere((p) => p.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Lỗi xóa: $e';
      notifyListeners();
      return false;
    }
  }
}

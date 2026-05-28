import '../models/product.dart';
import '../utils/database_config.dart';

/// Service CRUD cho bảng products trên PostgreSQL (qua HTTP)
class ProductService {
  final DatabaseConfig _db = DatabaseConfig();

  /// Lấy toàn bộ sản phẩm (sắp xếp theo tên)
  Future<List<Product>> getAll() async {
    final rows = await _db.execute(
      'SELECT * FROM products ORDER BY name ASC',
    );
    return rows.map((row) => Product.fromMap(row)).toList();
  }

  /// Tìm kiếm sản phẩm theo tên (cho autocomplete)
  Future<List<Product>> search(String query) async {
    if (query.trim().isEmpty) return getAll();
    final rows = await _db.execute(
      'SELECT * FROM products WHERE LOWER(name) LIKE LOWER(\$1) ORDER BY name ASC LIMIT 20',
      ['%${query.trim()}%'],
    );
    return rows.map((row) => Product.fromMap(row)).toList();
  }

  /// Thêm sản phẩm mới
  Future<Product> insert(Product product) async {
    final rows = await _db.execute(
      'INSERT INTO products (name, description, cost_price, selling_price) VALUES (\$1, \$2, \$3, \$4) RETURNING *',
      [
        product.name,
        product.description,
        product.costPrice,
        product.sellingPrice,
      ],
    );
    return Product.fromMap(rows.first);
  }

  /// Cập nhật sản phẩm
  Future<Product> update(Product product) async {
    final rows = await _db.execute(
      'UPDATE products SET name = \$1, description = \$2, cost_price = \$3, selling_price = \$4, updated_at = NOW() WHERE id = \$5 RETURNING *',
      [
        product.name,
        product.description,
        product.costPrice,
        product.sellingPrice,
        product.id,
      ],
    );
    return Product.fromMap(rows.first);
  }

  /// Xóa sản phẩm
  Future<void> delete(int id) async {
    await _db.execute(
      'DELETE FROM products WHERE id = \$1',
      [id],
    );
  }
}

/// Model đại diện cho một sản phẩm
class Product {
  final int? id;
  final String name;
  final String description;
  final double costPrice; // Giá nhập
  final double sellingPrice; // Giá bán

  Product({
    this.id,
    required this.name,
    this.description = '',
    required this.costPrice,
    required this.sellingPrice,
  });

  /// Tạo Product từ row database
  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] as int?,
      name: map['name'] as String? ?? '',
      description: map['description'] as String? ?? '',
      costPrice: (map['cost_price'] as num?)?.toDouble() ?? 0,
      sellingPrice: (map['selling_price'] as num?)?.toDouble() ?? 0,
    );
  }

  /// Chuyển sang Map để insert/update
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'cost_price': costPrice,
      'selling_price': sellingPrice,
    };
  }

  /// Copy with để tạo bản sao với thay đổi
  Product copyWith({
    int? id,
    String? name,
    String? description,
    double? costPrice,
    double? sellingPrice,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      costPrice: costPrice ?? this.costPrice,
      sellingPrice: sellingPrice ?? this.sellingPrice,
    );
  }

  @override
  String toString() => 'Product(id: $id, name: $name, giá bán: $sellingPrice)';
}

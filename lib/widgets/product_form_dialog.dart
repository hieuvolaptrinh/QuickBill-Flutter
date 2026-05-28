import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/product.dart';

/// Dialog thêm/sửa sản phẩm
class ProductFormDialog extends StatefulWidget {
  final Product? product; // null = thêm mới, có giá trị = chỉnh sửa

  const ProductFormDialog({super.key, this.product});

  @override
  State<ProductFormDialog> createState() => _ProductFormDialogState();
}

class _ProductFormDialogState extends State<ProductFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descController;
  late final TextEditingController _costPriceController;
  late final TextEditingController _sellingPriceController;

  bool get isEditing => widget.product != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.product?.name ?? '');
    _descController =
        TextEditingController(text: widget.product?.description ?? '');
    _costPriceController = TextEditingController(
      text: widget.product?.costPrice != null && widget.product!.costPrice > 0
          ? widget.product!.costPrice.toStringAsFixed(0)
          : '',
    );
    _sellingPriceController = TextEditingController(
      text: widget.product?.sellingPrice != null &&
              widget.product!.sellingPrice > 0
          ? widget.product!.sellingPrice.toStringAsFixed(0)
          : '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _costPriceController.dispose();
    _sellingPriceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Header ──
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        isEditing ? Icons.edit_note : Icons.add_box_rounded,
                        color: theme.colorScheme.primary,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isEditing ? 'Chỉnh sửa sản phẩm' : 'Thêm sản phẩm mới',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            isEditing
                                ? 'Cập nhật thông tin sản phẩm'
                                : 'Nhập thông tin sản phẩm',
                            style: TextStyle(
                              fontSize: 13,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.grey.shade100,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // ── Tên sản phẩm ──
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: 'Tên sản phẩm *',
                    hintText: 'VD: Gạo ST25',
                    prefixIcon: const Icon(Icons.inventory_2_outlined, size: 20),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                  ),
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Vui lòng nhập tên sản phẩm';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                // ── Mô tả chi tiết ──
                TextFormField(
                  controller: _descController,
                  decoration: InputDecoration(
                    labelText: 'Mô tả chi tiết',
                    hintText: 'VD: Gạo thơm dẻo, bao 25kg',
                    prefixIcon: const Icon(Icons.description_outlined, size: 20),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                  ),
                  maxLines: 3,
                  minLines: 2,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 14),

                // ── Row: Giá nhập + Giá bán ──
                Row(
                  children: [
                    // Giá nhập
                    Expanded(
                      child: TextFormField(
                        controller: _costPriceController,
                        decoration: InputDecoration(
                          labelText: 'Giá nhập *',
                          hintText: '0',
                          suffixText: 'đ',
                          prefixIcon:
                              const Icon(Icons.money_off_outlined, size: 20),
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12)),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly
                        ],
                        textInputAction: TextInputAction.next,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Nhập giá nhập';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Giá bán
                    Expanded(
                      child: TextFormField(
                        controller: _sellingPriceController,
                        decoration: InputDecoration(
                          labelText: 'Giá bán *',
                          hintText: '0',
                          suffixText: 'đ',
                          prefixIcon:
                              const Icon(Icons.sell_outlined, size: 20),
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12)),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly
                        ],
                        textInputAction: TextInputAction.done,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Nhập giá bán';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // ── Gợi ý lợi nhuận ──
                _buildProfitHint(theme),
                const SizedBox(height: 20),

                // ── Nút hành động ──
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Hủy'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: FilledButton.icon(
                        onPressed: _onSubmit,
                        icon: Icon(
                          isEditing ? Icons.save : Icons.add,
                          size: 18,
                        ),
                        label: Text(isEditing ? 'Lưu thay đổi' : 'Thêm sản phẩm'),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Hiển thị lợi nhuận dự kiến
  Widget _buildProfitHint(ThemeData theme) {
    return ListenableBuilder(
      listenable: Listenable.merge([_costPriceController, _sellingPriceController]),
      builder: (context, _) {
        final cost =
            double.tryParse(_costPriceController.text.trim()) ?? 0;
        final sell =
            double.tryParse(_sellingPriceController.text.trim()) ?? 0;
        final profit = sell - cost;

        if (cost <= 0 && sell <= 0) return const SizedBox.shrink();

        final isProfit = profit >= 0;
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: isProfit
                ? Colors.green.shade50
                : Colors.red.shade50,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isProfit
                  ? Colors.green.shade200
                  : Colors.red.shade200,
            ),
          ),
          child: Row(
            children: [
              Icon(
                isProfit
                    ? Icons.trending_up
                    : Icons.trending_down,
                size: 18,
                color: isProfit ? Colors.green.shade700 : Colors.red.shade700,
              ),
              const SizedBox(width: 8),
              Text(
                'Lợi nhuận: ${_formatCurrency(profit)}',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color:
                      isProfit ? Colors.green.shade700 : Colors.red.shade700,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _onSubmit() {
    if (!_formKey.currentState!.validate()) return;

    final product = Product(
      id: widget.product?.id,
      name: _nameController.text.trim(),
      description: _descController.text.trim(),
      costPrice: double.tryParse(_costPriceController.text.trim()) ?? 0,
      sellingPrice:
          double.tryParse(_sellingPriceController.text.trim()) ?? 0,
    );

    Navigator.pop(context, product);
  }

  String _formatCurrency(double amount) {
    final isNegative = amount < 0;
    final abs = amount.abs();
    String s = abs.toStringAsFixed(0);
    final buffer = StringBuffer();
    int count = 0;
    for (int i = s.length - 1; i >= 0; i--) {
      buffer.write(s[i]);
      count++;
      if (count % 3 == 0 && i > 0) buffer.write('.');
    }
    final formatted = buffer.toString().split('').reversed.join();
    final prefix = isNegative ? '-' : '+';
    return '$prefix$formatted' 'đ';
  }
}

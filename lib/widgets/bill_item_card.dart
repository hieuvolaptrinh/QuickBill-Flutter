import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/bill_item.dart';
import '../models/product.dart';
import '../viewmodels/product_viewmodel.dart';

/// Card nhập liệu cho mỗi dòng hàng hóa - có Autocomplete gợi ý sản phẩm
class BillItemCard extends StatefulWidget {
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
  State<BillItemCard> createState() => _BillItemCardState();
}

class _BillItemCardState extends State<BillItemCard> {
  List<Product> _suggestions = [];
  bool _showSuggestions = false;
  final FocusNode _nameFocus = FocusNode();
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;

  @override
  void initState() {
    super.initState();
    widget.item.nameController.addListener(_onNameChanged);
    _nameFocus.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    widget.item.nameController.removeListener(_onNameChanged);
    _nameFocus.removeListener(_onFocusChanged);
    _nameFocus.dispose();
    _removeOverlay();
    super.dispose();
  }

  void _onFocusChanged() {
    if (!_nameFocus.hasFocus) {
      _removeOverlay();
    }
  }

  void _onNameChanged() async {
    final query = widget.item.nameController.text.trim();

    if (query.isEmpty) {
      widget.item.priceController.clear();
      widget.onChanged();
      _removeOverlay();
      return;
    }

    try {
      final vm = context.read<ProductViewModel>();
      final results = await vm.searchProducts(query);

      Product? exactMatch;
      for (final p in results) {
        if (p.name.toLowerCase() == query.toLowerCase()) {
          exactMatch = p;
          break;
        }
      }

      if (exactMatch != null) {
        widget.item.priceController.text =
            exactMatch.sellingPrice.toStringAsFixed(0);
      } else {
        widget.item.priceController.clear();
      }
      widget.onChanged();

      if (mounted && _nameFocus.hasFocus) {
        setState(() {
          _suggestions = results;
          _showSuggestions = results.isNotEmpty;
        });
        if (_showSuggestions) {
          _showOverlay();
        } else {
          _removeOverlay();
        }
      }
    } catch (_) {
      // Ignore search errors silently
    }
  }

  void _showOverlay() {
    _removeOverlay();
    _overlayEntry = _createOverlayEntry();
    Overlay.of(context).insert(_overlayEntry!);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    _showSuggestions = false;
  }

  OverlayEntry _createOverlayEntry() {
    final renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;

    return OverlayEntry(
      builder: (context) => Positioned(
        width: size.width - 24,
        child: CompositedTransformFollower(
          link: _layerLink,
          showWhenUnlinked: false,
          offset: Offset(12, 46),
          child: Material(
            elevation: 6,
            borderRadius: BorderRadius.circular(12),
            shadowColor: Colors.black26,
            child: Container(
              constraints: const BoxConstraints(maxHeight: 200),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: ListView.separated(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                itemCount: _suggestions.length,
                separatorBuilder: (_, _) =>
                    Divider(height: 1, color: Colors.grey.shade100),
                itemBuilder: (context, index) {
                  final product = _suggestions[index];
                  return InkWell(
                    onTap: () => _selectProduct(product),
                    borderRadius: index == 0
                        ? const BorderRadius.vertical(
                            top: Radius.circular(12))
                        : index == _suggestions.length - 1
                            ? const BorderRadius.vertical(
                                bottom: Radius.circular(12))
                            : BorderRadius.zero,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      child: Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: Theme.of(context)
                                  .colorScheme
                                  .primaryContainer
                                  .withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            alignment: Alignment.center,
                            child: Icon(
                              Icons.inventory_2_outlined,
                              size: 16,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  product.name,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                if (product.description.isNotEmpty)
                                  Text(
                                    product.description,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey.shade600,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.green.shade50,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              _formatCurrency(product.sellingPrice),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Colors.green.shade700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Chọn sản phẩm từ gợi ý → điền tên + giá bán
  void _selectProduct(Product product) {
    widget.item.nameController.removeListener(_onNameChanged);
    widget.item.nameController.text = product.name;
    widget.item.priceController.text =
        product.sellingPrice.toStringAsFixed(0);
    widget.item.nameController.addListener(_onNameChanged);
    _removeOverlay();
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return CompositedTransformTarget(
      link: _layerLink,
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        elevation: 1,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 4, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Row 1: Số thứ tự + Tên (Autocomplete) + Nút xóa ──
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
                      '${widget.index + 1}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Tên món hàng với Autocomplete
                  Expanded(
                    child: TextField(
                      controller: widget.item.nameController,
                      focusNode: _nameFocus,
                      decoration: InputDecoration(
                        hintText: 'Nhập tên để tìm sản phẩm...',
                        isDense: true,
                        border: const OutlineInputBorder(),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 10),
                        suffixIcon: widget.item.nameController.text.isNotEmpty
                            ? GestureDetector(
                                onTap: () {
                                  widget.item.nameController.clear();
                                  widget.item.priceController.clear();
                                  widget.onChanged();
                                },
                                child: const Icon(Icons.clear, size: 18),
                              )
                            : const Icon(Icons.search, size: 18),
                      ),
                      style: const TextStyle(fontSize: 14),
                      textInputAction: TextInputAction.next,
                    ),
                  ),
                  // Nút xóa
                  IconButton(
                    onPressed: widget.onRemove,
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
                      controller: widget.item.quantityController,
                      decoration: const InputDecoration(
                        hintText: 'SL',
                        isDense: true,
                        border: OutlineInputBorder(),
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly
                      ],
                      style: const TextStyle(fontSize: 14),
                      textInputAction: TextInputAction.done,
                      onChanged: (_) => widget.onChanged(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text('×', style: TextStyle(fontSize: 16)),
                  const SizedBox(width: 8),
                  // Đơn giá
                  Expanded(
                    child: TextField(
                      controller: widget.item.priceController,
                      readOnly: true,
                      decoration: InputDecoration(
                        hintText: 'Đơn giá',
                        isDense: true,
                        border: const OutlineInputBorder(),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 10),
                        filled: true,
                        fillColor: theme.brightness == Brightness.dark
                            ? Colors.grey.shade800
                            : Colors.grey.shade100,
                      ),
                      style: TextStyle(
                        fontSize: 14,
                        color: theme.brightness == Brightness.dark
                            ? Colors.grey.shade400
                            : Colors.grey.shade600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Thành tiền
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 6),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer
                          .withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _formatCurrency(widget.item.totalPrice),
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

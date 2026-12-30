import 'package:material_ui/material_ui.dart';

import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import 'invoice.dart';

/// Ô nhập của một dòng sản phẩm.
class ItemInput {
  ItemInput([InvoiceItem? item])
    : name = TextEditingController(text: item?.name),
      quantity = TextEditingController(text: '${item?.quantity ?? 1}'),
      unitPrice = TextEditingController(text: item?.unitPrice.asInput);

  final TextEditingController name;
  final TextEditingController quantity;
  final TextEditingController unitPrice;

  /// Thành tiền; ô nào chưa hợp lệ thì tính là 0.
  double get total => (parseQuantity(quantity.text) ?? 0) * (parseAmount(unitPrice.text) ?? 0);

  /// Chỉ gọi sau khi form đã kiểm tra hợp lệ.
  InvoiceItem toItem() => InvoiceItem(
    name: name.text.trim(),
    quantity: parseQuantity(quantity.text)!,
    unitPrice: parseAmount(unitPrice.text)!,
  );

  void dispose() {
    name.dispose();
    quantity.dispose();
    unitPrice.dispose();
  }
}

/// Danh sách sản phẩm trong form hóa đơn.
class InvoiceItemsField extends StatelessWidget {
  const InvoiceItemsField({
    super.key,
    required this.items,
    required this.onAdd,
    required this.onRemove,
    required this.onChanged,
  });

  final List<ItemInput> items;
  final VoidCallback onAdd;
  final void Function(ItemInput item) onRemove;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: .stretch,
    spacing: 12,
    children: [
      for (final item in items) _buildItem(context, item),
      Align(
        alignment: .centerLeft,
        child: TextButton.icon(
          onPressed: onAdd,
          icon: const Icon(Icons.add_shopping_cart, size: 18),
          label: const Text('Thêm sản phẩm'),
        ),
      ),
    ],
  );

  Widget _buildItem(BuildContext context, ItemInput item) => Container(
    key: ObjectKey(item),
    padding: const .fromLTRB(12, 14, 12, 12),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      borderRadius: .circular(12),
    ),
    child: Column(
      crossAxisAlignment: .stretch,
      spacing: 12,
      children: [
        Row(
          crossAxisAlignment: .start,
          children: [
            Expanded(
              child: TextFormField(
                controller: item.name,
                decoration: const InputDecoration(labelText: 'Tên sản phẩm'),
                validator: requireText('Vui lòng nhập tên sản phẩm'),
              ),
            ),
            IconButton(
              tooltip: 'Bỏ sản phẩm',
              onPressed: () => onRemove(item),
              icon: const Icon(Icons.close, size: 20),
            ),
          ],
        ),
        Row(
          crossAxisAlignment: .start,
          spacing: 12,
          children: [
            Expanded(
              flex: 2,
              child: TextFormField(
                controller: item.quantity,
                keyboardType: .number,
                onChanged: (_) => onChanged(),
                decoration: const InputDecoration(labelText: 'Số lượng'),
                validator: (value) => parseQuantity(value ?? '') == null ? 'Không hợp lệ' : null,
              ),
            ),
            Expanded(
              flex: 3,
              child: TextFormField(
                controller: item.unitPrice,
                keyboardType: .number,
                onChanged: (_) => onChanged(),
                decoration: const InputDecoration(labelText: 'Đơn giá', suffixText: '₫'),
                validator: (value) => parseAmount(value ?? '') == null ? 'Không hợp lệ' : null,
              ),
            ),
          ],
        ),
        Text('Thành tiền: ${item.total.asMoney}', textAlign: .end),
      ],
    ),
  );
}

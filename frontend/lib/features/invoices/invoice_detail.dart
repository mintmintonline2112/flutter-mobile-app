import 'package:material_ui/material_ui.dart';

import '../../core/utils/formatters.dart';
import 'invoice.dart';

/// Hộp thoại xem các sản phẩm trong một hóa đơn.
class InvoiceDetail extends StatelessWidget {
  const InvoiceDetail(this.invoice, {super.key});

  final Invoice invoice;

  @override
  Widget build(BuildContext context) {
    final muted = TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant);
    return AlertDialog(
      title: Text('Hóa đơn #${invoice.id}'),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: .min,
            crossAxisAlignment: .stretch,
            spacing: 14,
            children: [
              Text(
                '${invoice.created.asDate} · ${invoice.payment} · ${invoice.status.value}\n'
                'Hạn thanh toán ${invoice.dueDate.asDate}',
                style: muted,
              ),
              const Divider(height: 1),
              if (invoice.items.isEmpty)
                const Text('Hóa đơn này chưa nhập sản phẩm. Bấm Sửa để thêm.'),
              for (final item in invoice.items)
                _buildLine(
                  Column(
                    crossAxisAlignment: .start,
                    children: [
                      Text(item.name, style: const TextStyle(fontWeight: .w600)),
                      Text('${item.quantity} × ${item.unitPrice.asMoney}', style: muted),
                    ],
                  ),
                  Text(item.total.asMoney),
                ),
              const Divider(height: 1),
              _buildLine(
                const Text('Tổng tiền', style: TextStyle(fontWeight: .w700)),
                Text(
                  invoice.total.asMoney,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: .w700),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Đóng'))],
    );
  }

  Widget _buildLine(Widget label, Widget value) => Row(
    spacing: 12,
    children: [
      Expanded(child: label),
      value,
    ],
  );
}

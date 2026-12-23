import 'package:material_ui/material_ui.dart';

import 'invoice.dart';

/// Nhãn trạng thái, bấm vào để đổi nhanh mà không cần mở form sửa.
class StatusMenu extends StatelessWidget {
  const StatusMenu({super.key, required this.status, required this.onChanged});

  final InvoiceStatus status;
  final void Function(InvoiceStatus status) onChanged;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == .dark;
    final foreground = dark ? status.color.shade100 : status.color.shade900;
    return PopupMenuButton<InvoiceStatus>(
      tooltip: 'Đổi trạng thái',
      initialValue: status,
      onSelected: (value) {
        if (value != status) onChanged(value);
      },
      itemBuilder: (_) => [
        for (final item in InvoiceStatus.values)
          PopupMenuItem(
            value: item,
            child: Row(
              spacing: 12,
              children: [
                Icon(item.icon, color: item.color, size: 20),
                Text(item.value),
              ],
            ),
          ),
      ],
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: dark ? status.color.shade900 : status.color.shade50,
          borderRadius: .circular(4),
        ),
        child: Padding(
          padding: const .fromLTRB(8, 4, 4, 4),
          child: Row(
            mainAxisSize: .min,
            children: [
              Text(
                status.value,
                style: TextStyle(color: foreground, fontWeight: .w600),
              ),
              Icon(Icons.arrow_drop_down, size: 18, color: foreground),
            ],
          ),
        ),
      ),
    );
  }
}

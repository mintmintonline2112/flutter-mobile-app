import 'package:material_ui/material_ui.dart';

import 'invoice.dart';

/// Nhãn trạng thái, bấm vào để đổi nhanh mà không cần mở form sửa.
class StatusMenu extends StatelessWidget {
  const StatusMenu({super.key, required this.status, required this.onChanged});

  final InvoiceStatus status;
  final void Function(InvoiceStatus status) onChanged;

  @override
  Widget build(BuildContext context) {
    final foreground = status.textColor(Theme.of(context).brightness);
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
          color: status.color.withValues(alpha: 0.18),
          borderRadius: .circular(20),
        ),
        child: Padding(
          padding: const .fromLTRB(10, 5, 6, 5),
          child: Row(
            mainAxisSize: .min,
            children: [
              Icon(status.icon, size: 14, color: foreground),
              const SizedBox(width: 6),
              Text(
                status.value,
                style: TextStyle(color: foreground, fontSize: 13, fontWeight: .w600),
              ),
              Icon(Icons.arrow_drop_down, size: 18, color: foreground),
            ],
          ),
        ),
      ),
    );
  }
}

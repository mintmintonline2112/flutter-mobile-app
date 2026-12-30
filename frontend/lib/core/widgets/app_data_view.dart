import 'package:material_ui/material_ui.dart';

import '../utils/breakpoints.dart';

class AppColumn<T> {
  const AppColumn(this.label, this.cell, {this.numeric = false});

  final String label;
  final Widget Function(T item) cell;
  final bool numeric;
}

/// Nội dung một dòng dữ liệu khi hiện dạng thẻ trên điện thoại.
typedef CardContent = ({Widget? leading, Widget title, Widget subtitle});

/// Danh sách dữ liệu dùng chung, có sẵn nút sửa/xóa: website hiện bảng, điện thoại hiện thẻ.
class AppDataView<T> extends StatelessWidget {
  const AppDataView({
    super.key,
    required this.items,
    required this.columns,
    required this.card,
    required this.emptyText,
    required this.onEdit,
    required this.onDelete,
    this.onTap,
  });

  final List<T> items;
  final List<AppColumn<T>> columns;
  final CardContent Function(T item) card;
  final String emptyText;
  final void Function(T item) onEdit;
  final void Function(T item) onDelete;
  final void Function(T item)? onTap;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Card(
        child: Padding(
          padding: const .all(48),
          child: Column(
            spacing: 12,
            children: [
              Icon(Icons.inbox_outlined, size: 40, color: Theme.of(context).colorScheme.primary),
              Text(emptyText, textAlign: .center),
            ],
          ),
        ),
      );
    }
    return context.isPhone ? _buildCards(context) : _buildTable(context);
  }

  Widget _buildCards(BuildContext context) => Column(
    spacing: 10,
    children: [for (final item in items) _buildCard(item, Theme.of(context).colorScheme)],
  );

  Widget _buildCard(T item, ColorScheme colors) {
    final (:leading, :title, :subtitle) = card(item);
    return Card(
      child: ListTile(
        contentPadding: const .fromLTRB(14, 4, 4, 4),
        leading: leading,
        onTap: switch (onTap) {
          null => null,
          final onTap => () => onTap(item),
        },
        title: title,
        subtitle: subtitle,
        trailing: _buildActions(item, colors),
      ),
    );
  }

  Widget _buildTable(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: LayoutBuilder(
        builder: (_, constraints) => SingleChildScrollView(
          scrollDirection: .horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: constraints.maxWidth),
            child: DataTable(
              showCheckboxColumn: false,
              headingTextStyle: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(color: colors.onSurfaceVariant),
              columns: [
                for (final column in columns)
                  DataColumn(label: Text(column.label), numeric: column.numeric),
                const DataColumn(label: Text('Thao tác'), numeric: true),
              ],
              rows: [for (final item in items) _buildRow(item, colors)],
            ),
          ),
        ),
      ),
    );
  }

  DataRow _buildRow(T item, ColorScheme colors) => DataRow(
    onSelectChanged: switch (onTap) {
      null => null,
      final onTap => (_) => onTap(item),
    },
    cells: [
      for (final column in columns) DataCell(column.cell(item)),
      DataCell(_buildActions(item, colors)),
    ],
  );

  Widget _buildActions(T item, ColorScheme colors) => Row(
    mainAxisSize: .min,
    children: [
      IconButton(
        tooltip: 'Sửa',
        color: colors.onSurfaceVariant,
        icon: const Icon(Icons.edit_outlined, size: 20),
        onPressed: () => onEdit(item),
      ),
      IconButton(
        tooltip: 'Xóa',
        // Màu đỏ chỉ hiện khi rê chuột hoặc nhấn, để danh sách đỡ rối
        style: ButtonStyle(
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) =>
                states.any(
                  const {WidgetState.hovered, WidgetState.pressed, WidgetState.focused}.contains,
                )
                ? colors.error
                : colors.onSurfaceVariant,
          ),
        ),
        icon: const Icon(Icons.delete_outline, size: 20),
        onPressed: () => onDelete(item),
      ),
    ],
  );
}

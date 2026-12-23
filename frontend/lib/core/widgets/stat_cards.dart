import 'package:material_ui/material_ui.dart';

import '../utils/breakpoints.dart';

/// Hàng thẻ số liệu: website xếp một hàng, điện thoại hai thẻ mỗi hàng.
class StatCards extends StatelessWidget {
  const StatCards(this.items, {super.key});

  final List<({String label, String value})> items;

  @override
  Widget build(BuildContext context) {
    final perRow = context.isPhone ? 2 : items.length;
    final gap = context.isPhone ? 12.0 : 16.0;
    return Column(
      spacing: gap,
      children: [
        for (var i = 0; i < items.length; i += perRow)
          Row(
            spacing: gap,
            children: [
              for (final item in items.skip(i).take(perRow))
                Expanded(child: _buildCard(context, item)),
            ],
          ),
      ],
    );
  }

  Widget _buildCard(BuildContext context, ({String label, String value}) item) => Card(
    child: Padding(
      padding: const .all(16),
      child: Column(
        crossAxisAlignment: .start,
        spacing: 4,
        children: [
          Text(item.label),
          FittedBox(
            fit: .scaleDown, // số tiền dài thì thu nhỏ chữ thay vì xuống dòng
            child: Text(
              item.value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: .bold),
            ),
          ),
        ],
      ),
    ),
  );
}

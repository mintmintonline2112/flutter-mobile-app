import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// Biểu đồ cột một dãy số liệu. Mỗi cột có số rút gọn; rê chuột hoặc chạm để xem số đầy đủ.
class BarChart extends StatelessWidget {
  const BarChart({
    super.key,
    required this.items,
    required this.formatShort,
    required this.formatFull,
  });

  final List<({String label, double value})> items;
  final String Function(double value) formatShort;
  final String Function(double value) formatFull;

  static const _barHeight = 170.0;

  @override
  Widget build(BuildContext context) {
    final highest = items.map((item) => item.value).fold(0.0, max);
    final colors = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: .end,
      children: [
        for (final (:label, :value) in items)
          Expanded(
            child: Tooltip(
              message: '$label: ${formatFull(value)}',
              triggerMode: .tap,
              child: Column(
                children: [
                  if (value > 0)
                    FittedBox(fit: .scaleDown, child: Text(formatShort(value), maxLines: 1)),
                  const SizedBox(height: 4),
                  TweenAnimationBuilder(
                    tween: Tween(begin: 0.0, end: highest == 0 ? 0.0 : value / highest),
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeOut,
                    builder: (_, ratio, _) => Container(
                      height: ratio * _barHeight,
                      width: 32,
                      decoration: BoxDecoration(
                        color: colors.primary,
                        borderRadius: const .vertical(top: .circular(4)),
                      ),
                    ),
                  ),
                  Divider(height: 1, color: colors.outlineVariant),
                  const SizedBox(height: 8),
                  Text(label),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

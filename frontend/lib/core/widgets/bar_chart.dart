import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// Biểu đồ cột một dãy số liệu, cột cuối (mới nhất) được tô đậm. Mỗi cột có số rút gọn; rê chuột hoặc chạm để xem số đầy đủ.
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
        for (final (index, (:label, :value)) in items.indexed)
          Expanded(
            child: Tooltip(
              message: '$label: ${formatFull(value)}',
              triggerMode: .tap,
              child: Column(
                children: [
                  if (value > 0)
                    FittedBox(
                      fit: .scaleDown,
                      child: Text(
                        formatShort(value),
                        maxLines: 1,
                        style: const TextStyle(fontWeight: .w600, fontSize: 13),
                      ),
                    ),
                  const SizedBox(height: 4),
                  TweenAnimationBuilder(
                    tween: Tween(begin: 0.0, end: highest == 0 ? 0.0 : value / highest),
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeOut,
                    builder: (_, ratio, _) => Container(
                      height: ratio * _barHeight,
                      width: 40,
                      decoration: BoxDecoration(
                        color: index == items.length - 1
                            ? colors.primary
                            : colors.primary.withValues(alpha: 0.35),
                        borderRadius: const .vertical(top: .circular(10)),
                      ),
                    ),
                  ),
                  Divider(height: 1, color: colors.outlineVariant),
                  const SizedBox(height: 8),
                  Text(label, style: TextStyle(color: colors.onSurfaceVariant)),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

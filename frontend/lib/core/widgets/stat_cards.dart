import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../utils/breakpoints.dart';

/// Kiểu màu của thẻ: xanh cho tiền đã có, vàng cho phần cần chú ý, trắng cho số đếm.
enum StatTone { brand, highlight, plain }

typedef StatItem = ({String label, String value, IconData icon, StatTone tone});

/// Hàng thẻ số liệu: website xếp một hàng, điện thoại hai thẻ mỗi hàng.
class StatCards extends StatelessWidget {
  const StatCards(this.items, {super.key});

  final List<StatItem> items;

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

  Widget _buildCard(BuildContext context, StatItem item) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = theme.brightness == .dark;
    final (:background, :foreground, :badge, :icon) = switch (item.tone) {
      .brand => (
        background: dark ? colors.primaryContainer : colors.primary,
        foreground: Colors.white,
        badge: Colors.white.withValues(alpha: 0.16),
        icon: Colors.white,
      ),
      .highlight => (
        background: AppColors.mango,
        foreground: AppColors.onMango,
        badge: Colors.white.withValues(alpha: 0.4),
        icon: AppColors.onMango,
      ),
      .plain => (
        background: colors.surface,
        foreground: colors.onSurface,
        badge: colors.primaryContainer,
        icon: colors.onPrimaryContainer,
      ),
    };
    return Card(
      color: background,
      shape: item.tone == .plain
          ? null
          : RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const .all(16),
        child: Column(
          crossAxisAlignment: .start,
          children: [
            Container(
              padding: const .all(8),
              decoration: BoxDecoration(color: badge, borderRadius: .circular(10)),
              child: Icon(item.icon, size: 20, color: icon),
            ),
            const SizedBox(height: 14),
            Text(
              item.label,
              style: TextStyle(color: foreground, fontWeight: .w500),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: .scaleDown, // số tiền dài thì thu nhỏ chữ thay vì xuống dòng
              child: Text(
                item.value,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: foreground,
                  fontWeight: .w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

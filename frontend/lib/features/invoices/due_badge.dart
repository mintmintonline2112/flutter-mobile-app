import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';

/// Nhãn vàng khi sắp tới hạn, đỏ khi quá hạn (trễ trên 30 ngày thì tô đậm); còn lâu thì ẩn.
class DueBadge extends StatelessWidget {
  const DueBadge(this.daysLeft, {super.key});

  /// Số ngày còn lại tới hạn, số âm là đã trễ.
  final int daysLeft;

  static const _soonDays = 3;
  static const _severeDays = -30;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (background, foreground) = switch (daysLeft) {
      > _soonDays => (null, null),
      >= 0 => (AppColors.mango, AppColors.onMango),
      >= _severeDays => (colors.errorContainer, colors.onErrorContainer),
      _ => (colors.error, colors.onError),
    };
    if (background == null) return const SizedBox.shrink();
    return DecoratedBox(
      decoration: BoxDecoration(color: background, borderRadius: .circular(20)),
      child: Padding(
        padding: const .symmetric(horizontal: 10, vertical: 5),
        child: Text(switch (daysLeft) {
          0 => 'Đến hạn hôm nay',
          > 0 => 'Còn $daysLeft ngày',
          _ => 'Quá hạn ${-daysLeft} ngày',
        }, style: TextStyle(color: foreground, fontSize: 13, fontWeight: .w600)),
      ),
    );
  }
}

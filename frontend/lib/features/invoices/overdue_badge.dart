import 'package:material_ui/material_ui.dart';

/// Nhãn đỏ báo hóa đơn quá hạn; trễ trên 30 ngày thì tô đậm.
class OverdueBadge extends StatelessWidget {
  const OverdueBadge(this.days, {super.key});

  final int days;

  static const _severeAfter = 30;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final severe = days > _severeAfter;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: severe ? colors.error : colors.errorContainer,
        borderRadius: .circular(20),
      ),
      child: Padding(
        padding: const .symmetric(horizontal: 10, vertical: 5),
        child: Text(
          'Quá hạn $days ngày',
          style: TextStyle(
            color: severe ? colors.onError : colors.onErrorContainer,
            fontSize: 13,
            fontWeight: .w600,
          ),
        ),
      ),
    );
  }
}

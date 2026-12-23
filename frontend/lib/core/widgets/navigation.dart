import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Các trang chính. Thêm trang mới vào đây thì menu web và điện thoại đều tự có.
const _destinations = [
  (path: '/', label: 'Khách hàng', icon: Icons.people),
  (path: '/dashboard', label: 'Tổng quan', icon: Icons.bar_chart),
];

int _currentIndex(BuildContext context) =>
    GoRouterState.of(context).uri.path == '/dashboard' ? 1 : 0;

/// Menu dưới đáy màn hình điện thoại.
class PhoneNavigation extends StatelessWidget {
  const PhoneNavigation({super.key});

  @override
  Widget build(BuildContext context) => NavigationBar(
    selectedIndex: _currentIndex(context),
    onDestinationSelected: (index) => context.go(_destinations[index].path),
    destinations: [
      for (final d in _destinations) NavigationDestination(icon: Icon(d.icon), label: d.label),
    ],
  );
}

/// Menu trên thanh đầu trang của website.
class WebNavigation extends StatelessWidget {
  const WebNavigation({super.key});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).appBarTheme.foregroundColor;
    final current = _currentIndex(context);
    return Row(
      mainAxisSize: .min,
      children: [
        for (final (index, d) in _destinations.indexed)
          TextButton(
            style: TextButton.styleFrom(foregroundColor: color),
            onPressed: () => context.go(d.path),
            child: Text(
              d.label,
              style: TextStyle(
                fontWeight: index == current ? .bold : .normal,
                decoration: index == current ? .underline : null,
                decorationColor: color,
              ),
            ),
          ),
      ],
    );
  }
}

class ThemeToggle extends StatelessWidget {
  const ThemeToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == .dark;
    return IconButton(
      tooltip: dark ? 'Chế độ sáng' : 'Chế độ tối',
      color: Theme.of(context).appBarTheme.foregroundColor,
      icon: Icon(dark ? Icons.light_mode : Icons.dark_mode),
      onPressed: () => themeMode.value = dark ? .light : .dark,
    );
  }
}

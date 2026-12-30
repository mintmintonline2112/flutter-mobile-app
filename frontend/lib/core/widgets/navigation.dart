import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'auth_scope.dart';

/// Các trang chính. Thêm trang mới vào đây thì menu web và điện thoại đều tự có.
const _destinations = [
  (path: '/', label: 'Khách hàng', icon: Icons.people_outline, selectedIcon: Icons.people),
  (
    path: '/dashboard',
    label: 'Tổng quan',
    icon: Icons.insert_chart_outlined,
    selectedIcon: Icons.insert_chart,
  ),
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
      for (final d in _destinations)
        NavigationDestination(
          icon: Icon(d.icon),
          selectedIcon: Icon(d.selectedIcon),
          label: d.label,
        ),
    ],
  );
}

/// Menu bên trái của website; màn hình vừa thì thu gọn thành cột biểu tượng.
class WebSidebar extends StatelessWidget {
  const WebSidebar({super.key});

  static const _expandedFrom = 960.0;

  @override
  Widget build(BuildContext context) {
    final expanded = MediaQuery.sizeOf(context).width >= _expandedFrom;
    final current = _currentIndex(context);
    return Material(
      color: AppColors.sidebar,
      child: SafeArea(
        right: false,
        child: SizedBox(
          width: expanded ? 236 : 104,
          child: Padding(
            padding: const .symmetric(horizontal: 12, vertical: 20),
            child: Column(
              crossAxisAlignment: .stretch,
              children: [
                _buildBrand(context, expanded),
                const SizedBox(height: 24),
                for (final (index, d) in _destinations.indexed)
                  Padding(
                    padding: const .only(bottom: 6),
                    child: _SidebarItem(
                      label: d.label,
                      icon: index == current ? d.selectedIcon : d.icon,
                      selected: index == current,
                      expanded: expanded,
                      onTap: () => context.go(d.path),
                    ),
                  ),
                const Spacer(),
                Align(
                  alignment: expanded ? .centerLeft : .center,
                  child: const Wrap(
                    children: [
                      ThemeToggle(color: Colors.white),
                      LogoutButton(color: Colors.white),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBrand(BuildContext context, bool expanded) => InkWell(
    borderRadius: .circular(12),
    onTap: () => context.go('/'),
    child: Padding(
      padding: const .all(4),
      child: Row(
        mainAxisAlignment: expanded ? .start : .center,
        spacing: 12,
        children: [
          Container(
            padding: const .all(9),
            decoration: BoxDecoration(color: AppColors.mango, borderRadius: .circular(12)),
            child: const Icon(
              Icons.receipt_long,
              size: 22,
              color: AppColors.onMango,
              semanticLabel: 'Trang chủ',
            ),
          ),
          if (expanded)
            const Expanded(
              child: Text(
                'Quản lý\nhóa đơn',
                style: TextStyle(color: Colors.white, fontWeight: .w700, height: 1.25),
              ),
            ),
        ],
      ),
    ),
  );
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.expanded,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final iconView = Icon(icon, size: 22, color: selected ? AppColors.mango : Colors.white70);
    final text = Text(
      label,
      maxLines: 1,
      overflow: .ellipsis,
      style: TextStyle(
        color: selected ? Colors.white : Colors.white70,
        fontSize: expanded ? 14 : 11,
        fontWeight: selected ? .w600 : .w500,
      ),
    );
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? Colors.white.withValues(alpha: 0.12) : Colors.transparent,
        borderRadius: .circular(12),
        child: InkWell(
          borderRadius: .circular(12),
          onTap: onTap,
          child: Padding(
            padding: .symmetric(horizontal: expanded ? 14 : 4, vertical: expanded ? 13 : 9),
            child: expanded
                ? Row(
                    spacing: 12,
                    children: [
                      iconView,
                      Expanded(child: text),
                    ],
                  )
                : Column(spacing: 4, children: [iconView, text]),
          ),
        ),
      ),
    );
  }
}

class ThemeToggle extends StatelessWidget {
  const ThemeToggle({super.key, this.color});

  final Color? color;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == .dark;
    return IconButton(
      tooltip: dark ? 'Chế độ sáng' : 'Chế độ tối',
      color: color,
      icon: Icon(dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
      onPressed: () => setThemeMode(dark ? .light : .dark),
    );
  }
}

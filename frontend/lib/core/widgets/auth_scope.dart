import 'package:material_ui/material_ui.dart';

/// Đưa hành động đăng xuất tới khung trang mà không phải truyền qua từng trang.
class AuthScope extends InheritedWidget {
  const AuthScope({super.key, required this.onLogout, required super.child});

  final VoidCallback onLogout;

  static AuthScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AuthScope>();

  @override
  bool updateShouldNotify(AuthScope oldWidget) => onLogout != oldWidget.onLogout;
}

class LogoutButton extends StatelessWidget {
  const LogoutButton({super.key, this.color});

  final Color? color;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Đăng xuất',
    color: color,
    icon: const Icon(Icons.logout),
    onPressed: AuthScope.maybeOf(context)?.onLogout,
  );
}

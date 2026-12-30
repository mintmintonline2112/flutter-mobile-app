import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/breakpoints.dart';
import 'auth_scope.dart';
import 'navigation.dart';

/// Khung trang dùng chung, tự chọn bố cục điện thoại hoặc website theo độ rộng màn hình.
class AppPage extends StatefulWidget {
  const AppPage({
    super.key,
    required this.title,
    required this.children,
    this.parentTitle,
    this.addLabel,
    this.onAdd,
  });

  final String title;

  /// Tên trang cha để quay lại; null nếu là trang chủ.
  final String? parentTitle;

  /// Chữ trên nút thêm; null nếu trang không có nút này.
  final String? addLabel;

  /// null thì chưa cho thêm (ví dụ đang tải dữ liệu).
  final VoidCallback? onAdd;
  final List<Widget> children;

  @override
  State<AppPage> createState() => _AppPageState();
}

class _AppPageState extends State<AppPage> {
  // Giữ nguyên nội dung ô tìm kiếm khi xoay điện thoại hoặc kéo cửa sổ làm đổi bố cục
  final _contentKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final content = Column(
      key: _contentKey,
      crossAxisAlignment: .stretch,
      spacing: context.isPhone ? 16 : 20,
      children: widget.children,
    );
    return context.isPhone
        ? _PhoneLayout(page: widget, content: content)
        : _WebLayout(page: widget, content: content);
  }
}

class _PhoneLayout extends StatelessWidget {
  const _PhoneLayout({required this.page, required this.content});

  final AppPage page;
  final Widget content;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: page.parentTitle == null ? null : BackButton(onPressed: () => context.go('/')),
        title: Text(page.title),
        actions: const [ThemeToggle(), LogoutButton()],
      ),
      bottomNavigationBar: page.parentTitle == null ? const PhoneNavigation() : null,
      floatingActionButton: switch ((page.addLabel, page.onAdd)) {
        (final label?, final onAdd?) => FloatingActionButton.extended(
          onPressed: onAdd,
          icon: const Icon(Icons.add),
          label: Text(label),
        ),
        _ => null,
      },
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const .fromLTRB(16, 16, 16, 96), // chừa chỗ cho nút thêm
          child: content,
        ),
      ),
    );
  }
}

class _WebLayout extends StatelessWidget {
  const _WebLayout({required this.page, required this.content});

  final AppPage page;
  final Widget content;

  static const _maxWidth = 1100.0;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Row(
      crossAxisAlignment: .stretch,
      children: [
        const WebSidebar(),
        Expanded(
          child: SafeArea(
            left: false,
            child: SingleChildScrollView(
              padding: const .all(28),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _maxWidth),
                  child: Column(
                    crossAxisAlignment: .stretch,
                    spacing: 20,
                    children: [
                      if (page.parentTitle case final parent?) _buildBreadcrumb(context, parent),
                      _buildTitle(context),
                      content,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _buildBreadcrumb(BuildContext context, String parent) => Row(
    children: [
      TextButton(onPressed: () => context.go('/'), child: Text(parent)),
      const Icon(Icons.chevron_right, size: 18),
      const SizedBox(width: 12),
      Flexible(child: Text(page.title, overflow: .ellipsis)),
    ],
  );

  Widget _buildTitle(BuildContext context) => Wrap(
    alignment: .spaceBetween,
    crossAxisAlignment: .center,
    spacing: 16,
    runSpacing: 12,
    children: [
      Text(
        page.title,
        style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: .w700),
      ),
      if (page.addLabel case final label?)
        FilledButton.icon(onPressed: page.onAdd, icon: const Icon(Icons.add), label: Text(label)),
    ],
  );
}

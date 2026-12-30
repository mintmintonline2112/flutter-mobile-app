import 'package:material_ui/material_ui.dart';

import '../utils/breakpoints.dart';

/// Thông báo và hộp thoại dùng chung, gọi trực tiếp từ context.
extension AppDialogs on BuildContext {
  void showMessage(String message) => ScaffoldMessenger.of(this)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(width: isPhone ? null : 420, content: Text(message)));

  /// Mở form thêm/sửa; lưu thành công thì báo [successMessage] và gọi [onSaved].
  Future<void> openForm(
    Widget form, {
    required String successMessage,
    required VoidCallback onSaved,
  }) async {
    final saved = await showDialog<bool>(context: this, builder: (_) => form);
    if (saved != true || !mounted) return;
    showMessage(successMessage);
    onSaved();
  }

  /// Hỏi lại rồi mới xóa, báo kết quả và gọi [onDone] để tải lại.
  Future<void> confirmDelete(
    String question, {
    required Future<void> Function() delete,
    required VoidCallback onDone,
  }) async {
    final confirmed = await showDialog<bool>(
      context: this,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: Text(question),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Hủy')),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    var message = 'Đã xóa';
    try {
      await delete();
    } catch (e) {
      message = '$e';
    }
    if (!mounted) return;
    showMessage(message);
    onDone();
  }
}

import 'package:material_ui/material_ui.dart';

/// Khung form thêm/sửa: kiểm tra dữ liệu, gọi [onSave] rồi đóng.
/// Server báo lỗi thì giữ form để người dùng sửa.
class FormDialog extends StatefulWidget {
  const FormDialog({super.key, required this.title, required this.onSave, required this.children});

  final String title;
  final Future<void> Function() onSave;
  final List<Widget> children;

  @override
  State<FormDialog> createState() => _FormDialogState();
}

class _FormDialogState extends State<FormDialog> {
  final _formKey = GlobalKey<FormState>();
  bool _saving = false;
  String? _error;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.onSave();
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = '$e';
      });
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: SizedBox(
      width: 440,
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const .only(top: 8),
          child: Column(
            mainAxisSize: .min,
            spacing: 16,
            children: [
              ...widget.children,
              if (_error case final error?)
                Text(error, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
          ),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: _saving ? null : () => Navigator.pop(context),
        child: const Text('Hủy'),
      ),
      FilledButton(onPressed: _saving ? null : _save, child: const Text('Lưu')),
    ],
  );
}

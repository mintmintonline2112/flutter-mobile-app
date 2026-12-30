import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/load_view.dart';
import 'auth_repository.dart';
import 'login_view_model.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.repository});

  final AuthRepository repository;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  late final _model = LoginViewModel(widget.repository)..load();

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const .all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              spacing: 24,
              children: [
                Container(
                  padding: const .all(16),
                  decoration: BoxDecoration(color: AppColors.mango, borderRadius: .circular(20)),
                  child: const Icon(Icons.receipt_long, size: 36, color: AppColors.onMango),
                ),
                Text(
                  'Quản lý hóa đơn',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: .w700),
                ),
                ListenableBuilder(
                  listenable: _model,
                  builder: (_, _) => LoadView(
                    state: _model.state,
                    onRetry: _model.load,
                    builder: (needsSetup) => _LoginForm(
                      needsSetup: needsSetup,
                      onSubmit: needsSetup ? widget.repository.setup : widget.repository.login,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _LoginForm extends StatefulWidget {
  const _LoginForm({required this.needsSetup, required this.onSubmit});

  final bool needsSetup;
  final Future<void> Function(String username, String password) onSubmit;

  @override
  State<_LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<_LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _hidden = true;
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_sending || !_formKey.currentState!.validate()) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      // Thành công thì router tự chuyển sang trang chính
      await widget.onSubmit(_username.text.trim(), _password.text);
    } catch (e) {
      _error = '$e';
    }
    if (mounted) setState(() => _sending = false);
  }

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const .all(20),
      child: AutofillGroup(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: .stretch,
            spacing: 16,
            children: [
              if (widget.needsSetup)
                const Text('Chưa có tài khoản nào. Hãy tạo tài khoản đầu tiên để bắt đầu.'),
              TextFormField(
                controller: _username,
                autocorrect: false,
                autofillHints: const [AutofillHints.username],
                textInputAction: .next,
                decoration: const InputDecoration(labelText: 'Tên đăng nhập'),
                validator: requireText('Vui lòng nhập tên đăng nhập'),
              ),
              TextFormField(
                controller: _password,
                obscureText: _hidden,
                autofillHints: [
                  widget.needsSetup ? AutofillHints.newPassword : AutofillHints.password,
                ],
                onFieldSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: 'Mật khẩu',
                  suffixIcon: IconButton(
                    tooltip: _hidden ? 'Hiện mật khẩu' : 'Ẩn mật khẩu',
                    icon: Icon(_hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                    onPressed: () => setState(() => _hidden = !_hidden),
                  ),
                ),
                validator: widget.needsSetup
                    ? (value) =>
                          (value ?? '').length < 8 ? 'Mật khẩu phải có ít nhất 8 ký tự' : null
                    : requireText('Vui lòng nhập mật khẩu'),
              ),
              if (widget.needsSetup)
                TextFormField(
                  obscureText: _hidden,
                  onFieldSubmitted: (_) => _submit(),
                  decoration: const InputDecoration(labelText: 'Nhập lại mật khẩu'),
                  validator: (value) =>
                      value == _password.text ? null : 'Mật khẩu nhập lại không khớp',
                ),
              if (_error case final error?)
                Text(error, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              FilledButton(
                onPressed: _sending ? null : _submit,
                child: Text(widget.needsSetup ? 'Tạo tài khoản' : 'Đăng nhập'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

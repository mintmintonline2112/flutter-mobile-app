import '../../core/state/load_view_model.dart';
import 'auth_repository.dart';

/// Dữ liệu là true khi cần tạo tài khoản đầu tiên.
class LoginViewModel extends LoadViewModel<bool> {
  LoginViewModel(this._repository);

  final AuthRepository _repository;

  @override
  Future<bool> fetch() => _repository.needsSetup();
}

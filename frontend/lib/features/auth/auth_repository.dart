import '../../core/api/api_client.dart';

class AuthRepository {
  const AuthRepository(this._api);

  final ApiClient _api;

  /// true khi server chưa có tài khoản nào.
  Future<bool> needsSetup() => _api.getOne('/auth/status', (json) => json['needsSetup'] as bool);

  Future<void> login(String username, String password) => _signIn('login', username, password);

  /// Tạo tài khoản đầu tiên rồi đăng nhập luôn.
  Future<void> setup(String username, String password) => _signIn('setup', username, password);

  Future<void> _signIn(String action, String username, String password) async {
    final json = await _api.post('/auth/$action', {'username': username, 'password': password});
    await _api.session.signIn((json as Json)['token'] as String);
  }

  /// Mất mạng thì vẫn đăng xuất trên máy này.
  Future<void> logout() async {
    try {
      await _api.post('/auth/logout', const {});
    } on ApiException {
      // Token trên server tự hết hạn
    }
    await _api.session.clear();
  }
}

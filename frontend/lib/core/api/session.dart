import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Phiên đăng nhập, nhớ cho lần mở sau. Chỉ lưu token (có hạn 30 ngày), không lưu mật khẩu.
class Session extends ChangeNotifier {
  Session({this._token});

  static const _key = 'authToken';

  String? _token;
  String? get token => _token;
  bool get signedIn => _token != null;

  Future<void> load() async {
    try {
      _token = (await SharedPreferences.getInstance()).getString(_key);
    } catch (e) {
      debugPrint('Không đọc được phiên đăng nhập: $e');
    }
  }

  Future<void> signIn(String token) => _change(token);

  Future<void> clear() => _change(null);

  Future<void> _change(String? token) async {
    _token = token;
    notifyListeners();
    try {
      final storage = await SharedPreferences.getInstance();
      await (token == null ? storage.remove(_key) : storage.setString(_key, token));
    } catch (e) {
      debugPrint('Không lưu được phiên đăng nhập: $e');
    }
  }
}

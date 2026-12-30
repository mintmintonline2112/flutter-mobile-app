import 'dart:async';

import 'package:flutter/foundation.dart';

/// Trạng thái dữ liệu của một trang.
sealed class LoadState<T> {
  const LoadState();
}

final class Loading<T> extends LoadState<T> {
  const Loading();
}

final class Loaded<T> extends LoadState<T> {
  const Loaded(this.data);
  final T data;
}

final class LoadFailed<T> extends LoadState<T> {
  const LoadFailed(this.message);
  final String message;
}

/// Lớp cha cho view model của các trang: lớp con chỉ cần viết [fetch].
abstract class LoadViewModel<T> extends ChangeNotifier {
  LoadState<T> _state = const Loading();
  LoadState<T> get state => _state;

  Timer? _debounce;
  int _request = 0;
  bool _disposed = false;

  @protected
  Future<T> fetch();

  Future<void> load() async {
    _debounce?.cancel();
    final request = ++_request;
    LoadState<T> result;
    try {
      result = Loaded(await fetch());
    } catch (e) {
      result = LoadFailed('$e');
    }
    // Bỏ qua nếu trang đã đóng hoặc đã có lần tải mới hơn
    if (_disposed || request != _request) return;
    _state = result;
    notifyListeners();
  }

  /// Dùng cho ô tìm kiếm: chờ người dùng ngừng gõ rồi mới tải.
  void loadLater() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), load);
  }

  @override
  void dispose() {
    _disposed = true;
    _debounce?.cancel();
    super.dispose();
  }
}

/// Thêm chuyển trang cho view model có danh sách dài.
mixin Paging<T> on LoadViewModel<T> {
  int _page = 0;

  @protected
  int get page => _page;

  void goToPage(int page) {
    _page = page;
    load();
  }

  /// Điều kiện tìm vừa đổi: quay về trang đầu rồi tải lại.
  @protected
  void searchChanged() {
    _page = 0;
    loadLater();
  }
}

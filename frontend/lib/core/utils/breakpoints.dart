import 'package:material_ui/material_ui.dart';

extension Breakpoints on BuildContext {
  /// Màn hình hẹp thì dùng giao diện điện thoại, còn lại dùng giao diện website.
  bool get isPhone => MediaQuery.sizeOf(this).width < 600;
}

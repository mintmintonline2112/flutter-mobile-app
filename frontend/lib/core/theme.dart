import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Chế độ sáng/tối của toàn app; ban đầu theo cài đặt của máy.
final themeMode = ValueNotifier<ThemeMode>(.system);

const _themeKey = 'themeMode';

/// Đọc chế độ đã chọn lần trước. Đọc lỗi thì giữ theo cài đặt của máy, app vẫn mở bình thường.
Future<void> loadThemeMode() async {
  try {
    final saved = (await SharedPreferences.getInstance()).getString(_themeKey);
    themeMode.value = ThemeMode.values.asNameMap()[saved] ?? .system;
  } catch (e) {
    debugPrint('Không đọc được chế độ sáng/tối: $e');
  }
}

/// Đổi chế độ sáng/tối và nhớ cho lần mở sau.
Future<void> setThemeMode(ThemeMode mode) async {
  themeMode.value = mode;
  try {
    await (await SharedPreferences.getInstance()).setString(_themeKey, mode.name);
  } catch (e) {
    debugPrint('Không lưu được chế độ sáng/tối: $e');
  }
}

/// Màu thương hiệu dùng ngoài ColorScheme.
abstract final class AppColors {
  /// Nền menu bên trái, giữ nguyên ở cả chế độ sáng và tối.
  static const sidebar = Color(0xFF0E3B32);

  /// Vàng xoài: điểm nhấn, số tiền chờ thu, nút thêm trên điện thoại.
  static const mango = Color(0xFFFFC145);
  static const onMango = Color(0xFF3A2600);
}

const _light = (
  background: Color(0xFFF1F6F3),
  card: Colors.white,
  muted: Color(0xFFE3EDE8),
  border: Color(0xFFD6E3DD),
  text: Color(0xFF12241F),
  subtext: Color(0xFF52665F),
  primary: Color(0xFF0B7A5E),
  onPrimary: Colors.white,
  primarySoft: Color(0xFFCDEBDF),
  onPrimarySoft: Color(0xFF07503E),
);

const _dark = (
  background: Color(0xFF0B1613),
  card: Color(0xFF13231E),
  muted: Color(0xFF20362F),
  border: Color(0xFF29423A),
  text: Color(0xFFE6F1EC),
  subtext: Color(0xFFA3B8B0),
  primary: Color(0xFF55D3A9),
  onPrimary: Color(0xFF00382A),
  primarySoft: Color(0xFF154D3E),
  onPrimarySoft: Color(0xFFB9F1DC),
);

ThemeData buildTheme(Brightness brightness) {
  final c = brightness == .dark ? _dark : _light;
  final colors = ColorScheme.fromSeed(seedColor: _light.primary, brightness: brightness).copyWith(
    primary: c.primary,
    onPrimary: c.onPrimary,
    primaryContainer: c.primarySoft,
    onPrimaryContainer: c.onPrimarySoft,
    secondaryContainer: c.primarySoft,
    onSecondaryContainer: c.onPrimarySoft,
    surface: c.card,
    onSurface: c.text,
    onSurfaceVariant: c.subtext,
    surfaceContainerLow: c.background,
    surfaceContainerHighest: c.muted,
    outlineVariant: c.border,
  );
  final button = ButtonStyle(
    shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
    minimumSize: const WidgetStatePropertyAll(Size(0, 46)),
    textStyle: const WidgetStatePropertyAll(
      TextStyle(fontFamily: 'BeVietnamPro', fontWeight: .w600, fontSize: 14),
    ),
  );
  OutlineInputBorder inputBorder(Color color, [double width = 1]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: color, width: width),
  );

  return ThemeData(
    colorScheme: colors,
    fontFamily: 'BeVietnamPro',
    scaffoldBackgroundColor: c.background,
    visualDensity: VisualDensity.standard,
    appBarTheme: AppBarThemeData(
      backgroundColor: c.background,
      foregroundColor: c.text,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: 'BeVietnamPro',
        color: c.text,
        fontSize: 22,
        fontWeight: .w700,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: c.card,
      surfaceTintColor: Colors.transparent,
      indicatorColor: c.primarySoft,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.mango,
      foregroundColor: AppColors.onMango,
      elevation: 2,
    ),
    filledButtonTheme: FilledButtonThemeData(style: button),
    textButtonTheme: TextButtonThemeData(style: button),
    inputDecorationTheme: InputDecorationThemeData(
      border: inputBorder(c.border),
      enabledBorder: inputBorder(c.border),
      focusedBorder: inputBorder(c.primary, 2),
      isDense: true,
      filled: true,
      fillColor: c.card,
      hintStyle: TextStyle(color: c.subtext),
    ),
    cardTheme: CardThemeData(
      color: c.card,
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: c.border),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: c.card,
      selectedColor: c.primarySoft,
      side: BorderSide(color: c.border),
      shape: const StadiumBorder(),
    ),
    dataTableTheme: DataTableThemeData(
      headingRowColor: WidgetStatePropertyAll(c.card),
      dataRowMinHeight: 60,
      dataRowMaxHeight: 60,
      dividerThickness: 0.6,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}

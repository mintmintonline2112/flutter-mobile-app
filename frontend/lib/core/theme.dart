import 'package:material_ui/material_ui.dart';

/// Chế độ sáng/tối của toàn app; ban đầu theo cài đặt của máy.
final themeMode = ValueNotifier<ThemeMode>(.system);

ThemeData buildTheme(Brightness brightness) {
  final dark = brightness == .dark;
  final colors = dark
      ? ColorScheme.fromSeed(seedColor: Colors.indigo, brightness: .dark)
      : ColorScheme.fromSeed(seedColor: Colors.indigo, surface: Colors.white);
  final button = ButtonStyle(
    shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.circular(6))),
    minimumSize: const WidgetStatePropertyAll(Size(0, 44)),
  );
  final cardColor = dark ? colors.surfaceContainer : colors.surface;

  return ThemeData(
    colorScheme: colors,
    scaffoldBackgroundColor: dark ? colors.surface : const Color(0xFFF5F6FA),
    visualDensity: VisualDensity.standard,
    appBarTheme: AppBarThemeData(
      backgroundColor: dark ? colors.surfaceContainerHigh : colors.primary,
      foregroundColor: dark ? colors.onSurface : colors.onPrimary,
    ),
    filledButtonTheme: FilledButtonThemeData(style: button),
    textButtonTheme: TextButtonThemeData(style: button),
    inputDecorationTheme: InputDecorationThemeData(
      border: const OutlineInputBorder(),
      isDense: true,
      filled: true,
      fillColor: cardColor,
    ),
    cardTheme: CardThemeData(
      color: cardColor,
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: colors.outlineVariant),
      ),
    ),
    dialogTheme: DialogThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}

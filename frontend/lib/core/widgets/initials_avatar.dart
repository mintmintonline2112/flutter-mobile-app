import 'package:material_ui/material_ui.dart';

/// Ô vuông bo góc có chữ cái đầu của họ và tên; mỗi tên luôn ra cùng một màu.
class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar(this.name, {super.key});

  final String name;

  static const _palette = [
    (soft: Color(0xFFCDEBDF), strong: Color(0xFF07503E)),
    (soft: Color(0xFFFFE6B0), strong: Color(0xFF6B4300)),
    (soft: Color(0xFFFFD8CF), strong: Color(0xFF8A2E1A)),
    (soft: Color(0xFFCFE6F7), strong: Color(0xFF134C73)),
    (soft: Color(0xFFF3D5E6), strong: Color(0xFF752652)),
    (soft: Color(0xFFE2EBC0), strong: Color(0xFF48560F)),
  ];

  String get _initials {
    final words = name.trim().split(RegExp(r'\s+')).where((word) => word.isNotEmpty).toList();
    if (words.isEmpty) return '?';
    final first = words.first.characters.first;
    return (words.length == 1 ? first : first + words.last.characters.first).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final color = _palette[name.runes.fold(0, (sum, rune) => sum + rune) % _palette.length];
    final dark = Theme.of(context).brightness == .dark;
    return ExcludeSemantics(
      child: Container(
        width: 40,
        height: 40,
        alignment: .center,
        decoration: BoxDecoration(
          color: dark ? color.strong : color.soft,
          borderRadius: .circular(12),
        ),
        child: Text(
          _initials,
          textScaler: .noScaling,
          style: TextStyle(
            color: dark ? color.soft : color.strong,
            fontSize: 14,
            fontWeight: .w700,
          ),
        ),
      ),
    );
  }
}

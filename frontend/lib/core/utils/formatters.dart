import 'package:intl/intl.dart';

final _money = NumberFormat('#,##0.##', 'vi');
final _shortMoney = NumberFormat.compact(locale: 'vi');
final _date = DateFormat('dd/MM/yyyy');

extension MoneyFormat on num {
  /// 1500000 -> 1.500.000 ₫
  String get asMoney => '${_money.format(this)} ₫';

  /// 1500000.0 -> 1500000, để điền vào ô nhập
  String get asInput => toStringAsFixed(2).replaceFirst(RegExp(r'\.00$'), '');

  /// 1500000 -> 1,5 Tr
  String get asShortMoney => _shortMoney.format(this);
}

extension DateFormatting on DateTime {
  /// 23/12/2026
  String get asDate => _date.format(this);

  /// 2026-12-23, định dạng API dùng
  String get asIsoDate => toIso8601String().substring(0, 10);
}

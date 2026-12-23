final _phone = RegExp(r'^\+?[0-9 ]{8,20}$');
final _amount = RegExp(r'^\d{1,13}(\.\d{1,2})?$');

/// Số không âm, tối đa 2 chữ số thập phân; sai định dạng thì trả về null.
double? parseAmount(String text) => _amount.hasMatch(text.trim()) ? .parse(text.trim()) : null;

String? Function(String?) requireText(String message) =>
    (value) => (value ?? '').trim().isEmpty ? message : null;

String? validateAmount(String? value) =>
    parseAmount(value ?? '') == null ? 'Vui lòng nhập số tiền hợp lệ' : null;

String? validateOptionalPhone(String? value) => switch ((value ?? '').trim()) {
  '' => null,
  final phone when _phone.hasMatch(phone) => null,
  _ => 'Số điện thoại không hợp lệ',
};

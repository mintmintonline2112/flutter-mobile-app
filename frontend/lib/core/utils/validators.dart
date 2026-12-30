final _phone = RegExp(r'^\+?[0-9 ]{8,20}$');
final _amount = RegExp(r'^\d{1,13}(\.\d{1,2})?$');
final _groupedAmount = RegExp(r'^\d{1,3}(\.\d{3})+$');

/// Số không âm, tối đa 2 chữ số thập phân; sai định dạng thì trả về null.
/// Nhận cả số có dấu chấm ngăn hàng nghìn như 3.600.000.
double? parseAmount(String text) {
  var amount = text.trim();
  if (_groupedAmount.hasMatch(amount)) amount = amount.replaceAll('.', '');
  return _amount.hasMatch(amount) ? .parse(amount) : null;
}

/// Số nguyên từ 1 đến 1.000.000; sai thì trả về null.
int? parseQuantity(String text) => switch (int.tryParse(text.trim())) {
  final quantity? when quantity >= 1 && quantity <= 1000000 => quantity,
  _ => null,
};

String? Function(String?) requireText(String message) =>
    (value) => (value ?? '').trim().isEmpty ? message : null;

String? validateAmount(String? value) =>
    parseAmount(value ?? '') == null ? 'Vui lòng nhập số tiền hợp lệ' : null;

String? validateOptionalPhone(String? value) => switch ((value ?? '').trim()) {
  '' => null,
  final phone when _phone.hasMatch(phone) => null,
  _ => 'Số điện thoại không hợp lệ',
};

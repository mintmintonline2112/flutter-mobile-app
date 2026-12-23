import 'package:material_ui/material_ui.dart';

import '../../core/utils/breakpoints.dart';
import '../../core/utils/validators.dart';
import 'invoice.dart';

enum _SearchBy {
  status('Trạng thái'),
  payment('Thanh toán'),
  total('Tổng tiền');

  const _SearchBy(this.label);
  final String label;
}

/// Chọn kiểu tìm rồi nhập giá trị; mỗi thay đổi hợp lệ được báo qua [onChanged].
class InvoiceSearchBar extends StatefulWidget {
  const InvoiceSearchBar({super.key, required this.onChanged});

  final void Function(InvoiceFilter filter) onChanged;

  @override
  State<InvoiceSearchBar> createState() => _InvoiceSearchBarState();
}

class _InvoiceSearchBarState extends State<InvoiceSearchBar> {
  final _text = TextEditingController();
  _SearchBy _searchBy = .status;
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _changeSearchBy(_SearchBy value) {
    setState(() {
      _searchBy = value;
      _error = null;
      _text.clear();
    });
    widget.onChanged(const InvoiceFilter());
  }

  void _onTextChanged(String value) {
    final text = value.trim();
    final total = _searchBy == .total ? parseAmount(text) : null;
    final invalid = _searchBy == .total && text.isNotEmpty && total == null;
    setState(() => _error = invalid ? 'Số tiền không hợp lệ' : null);
    if (invalid) return;
    widget.onChanged(switch (_searchBy) {
      _ when text.isEmpty => const InvoiceFilter(),
      .total => InvoiceFilter(total: total),
      _ => InvoiceFilter(payment: text),
    });
  }

  @override
  Widget build(BuildContext context) {
    final field = _searchBy == .status ? _buildStatusField() : _buildTextField();
    return Row(
      crossAxisAlignment: .start,
      spacing: 12,
      children: context.isPhone
          ? [Expanded(flex: 2, child: _buildSearchBy()), Expanded(flex: 3, child: field)]
          : [SizedBox(width: 180, child: _buildSearchBy()), SizedBox(width: 300, child: field)],
    );
  }

  Widget _buildSearchBy() => DropdownButtonFormField<_SearchBy>(
    initialValue: _searchBy,
    isExpanded: true,
    decoration: const InputDecoration(labelText: 'Tìm theo'),
    items: [for (final by in _SearchBy.values) DropdownMenuItem(value: by, child: Text(by.label))],
    onChanged: (value) => _changeSearchBy(value!),
  );

  Widget _buildStatusField() => DropdownButtonFormField<InvoiceStatus?>(
    initialValue: null,
    isExpanded: true,
    decoration: const InputDecoration(labelText: 'Trạng thái'),
    items: [
      const DropdownMenuItem(value: null, child: Text('Tất cả')),
      for (final status in InvoiceStatus.values)
        DropdownMenuItem(value: status, child: Text(status.value)),
    ],
    onChanged: (status) => widget.onChanged(InvoiceFilter(status: status)),
  );

  Widget _buildTextField() => TextField(
    controller: _text,
    onChanged: _onTextChanged,
    decoration: InputDecoration(
      hintText: _searchBy == .total ? 'Nhập đúng số tiền' : 'Hình thức thanh toán',
      prefixIcon: const Icon(Icons.search),
      errorText: _error,
    ),
  );
}

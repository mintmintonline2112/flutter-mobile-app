import 'package:material_ui/material_ui.dart';

import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/form_dialog.dart';
import 'invoice.dart';

class InvoiceForm extends StatefulWidget {
  const InvoiceForm({super.key, required this.onSave, this.invoice});

  final Future<void> Function(Invoice invoice) onSave;
  final Invoice? invoice;

  @override
  State<InvoiceForm> createState() => _InvoiceFormState();
}

class _InvoiceFormState extends State<InvoiceForm> {
  late final _total = TextEditingController(
    text: widget.invoice?.total.toStringAsFixed(2).replaceFirst(RegExp(r'\.00$'), ''),
  );
  late final _payment = TextEditingController(text: widget.invoice?.payment);
  late InvoiceStatus _status = widget.invoice?.status ?? .sent;
  late DateTime _created = widget.invoice?.created ?? .now();
  late final _createdText = TextEditingController(text: _created.asDate);

  @override
  void dispose() {
    _total.dispose();
    _payment.dispose();
    _createdText.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _created,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) return;
    _created = date;
    _createdText.text = date.asDate;
  }

  Future<void> _save() => widget.onSave(
    Invoice(
      id: widget.invoice?.id,
      total: parseAmount(_total.text)!,
      payment: _payment.text.trim(),
      status: _status,
      created: _created,
    ),
  );

  @override
  Widget build(BuildContext context) => FormDialog(
    title: switch (widget.invoice) {
      null => 'Thêm hóa đơn',
      Invoice(:final id) => 'Sửa hóa đơn #$id',
    },
    onSave: _save,
    children: [
      TextFormField(
        controller: _total,
        autofocus: true,
        keyboardType: .number,
        decoration: const InputDecoration(labelText: 'Tổng tiền', suffixText: '₫'),
        validator: validateAmount,
      ),
      TextFormField(
        controller: _payment,
        decoration: const InputDecoration(
          labelText: 'Hình thức thanh toán',
          hintText: 'Tiền mặt, chuyển khoản, thẻ…',
        ),
        validator: requireText('Vui lòng nhập hình thức thanh toán'),
      ),
      DropdownButtonFormField<InvoiceStatus>(
        initialValue: _status,
        isExpanded: true,
        decoration: const InputDecoration(labelText: 'Trạng thái'),
        items: [
          for (final status in InvoiceStatus.values)
            DropdownMenuItem(value: status, child: Text(status.value)),
        ],
        onChanged: (value) => _status = value!,
      ),
      TextFormField(
        controller: _createdText,
        readOnly: true,
        onTap: _pickDate,
        decoration: const InputDecoration(
          labelText: 'Ngày tạo',
          suffixIcon: Icon(Icons.calendar_today),
        ),
      ),
    ],
  );
}

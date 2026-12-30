import 'package:material_ui/material_ui.dart';

import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/form_dialog.dart';
import 'invoice.dart';
import 'invoice_items_field.dart';

class InvoiceForm extends StatefulWidget {
  const InvoiceForm({super.key, required this.onSave, this.invoice});

  final Future<void> Function(Invoice invoice) onSave;
  final Invoice? invoice;

  @override
  State<InvoiceForm> createState() => _InvoiceFormState();
}

class _InvoiceFormState extends State<InvoiceForm> {
  late final _total = TextEditingController(text: widget.invoice?.total.asInput);
  late final _items = [...?widget.invoice?.items.map(ItemInput.new)];
  late String? _payment = _initialPayment();
  late final _payments = [
    ...paymentMethods,
    // Hóa đơn cũ có hình thức khác thì vẫn giữ được khi sửa
    if (_payment case final payment? when !paymentMethods.contains(payment)) payment,
  ];
  late InvoiceStatus _status = widget.invoice?.status ?? .sent;
  late DateTime _created = widget.invoice?.created ?? .now();
  late final _createdText = TextEditingController(text: _created.asDate);

  @override
  void dispose() {
    _total.dispose();
    _createdText.dispose();
    for (final item in _items) {
      item.dispose();
    }
    super.dispose();
  }

  /// Hóa đơn cũ gõ tay "chuyển khoản" vẫn khớp với lựa chọn "Chuyển khoản".
  String? _initialPayment() {
    final saved = widget.invoice?.payment;
    if (saved == null) return null;
    return paymentMethods.firstWhere(
      (method) => method.toLowerCase() == saved.toLowerCase(),
      orElse: () => saved,
    );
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
      total: _items.isEmpty ? parseAmount(_total.text)! : _itemsTotal,
      payment: _payment!,
      status: _status,
      created: _created,
      items: [for (final item in _items) item.toItem()],
    ),
  );

  double get _itemsTotal => _items.fold(0, (sum, item) => sum + item.total);

  void _removeItem(ItemInput item) {
    setState(() => _items.remove(item));
    // Đợi ô nhập được gỡ khỏi màn hình rồi mới hủy
    WidgetsBinding.instance.addPostFrameCallback((_) => item.dispose());
  }

  @override
  Widget build(BuildContext context) => FormDialog(
    title: switch (widget.invoice) {
      null => 'Thêm hóa đơn',
      Invoice(:final id) => 'Sửa hóa đơn #$id',
    },
    onSave: _save,
    children: [
      InvoiceItemsField(
        items: _items,
        onAdd: () => setState(() => _items.add(ItemInput())),
        onRemove: _removeItem,
        onChanged: () => setState(() {}),
      ),
      if (_items.isEmpty)
        TextFormField(
          controller: _total,
          keyboardType: .number,
          decoration: const InputDecoration(labelText: 'Tổng tiền', suffixText: '₫'),
          validator: validateAmount,
        )
      else
        InputDecorator(
          decoration: const InputDecoration(labelText: 'Tổng tiền (tự cộng)'),
          child: Text(_itemsTotal.asMoney, style: const TextStyle(fontWeight: .w700)),
        ),
      DropdownButtonFormField<String>(
        initialValue: _payment,
        isExpanded: true,
        decoration: const InputDecoration(labelText: 'Hình thức thanh toán'),
        items: [
          for (final payment in _payments) DropdownMenuItem(value: payment, child: Text(payment)),
        ],
        onChanged: (value) => _payment = value,
        validator: requireText('Vui lòng chọn hình thức thanh toán'),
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

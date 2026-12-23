import 'package:material_ui/material_ui.dart';

import '../../core/utils/validators.dart';
import '../../core/widgets/form_dialog.dart';
import 'customer.dart';

class CustomerForm extends StatefulWidget {
  const CustomerForm({super.key, required this.onSave, this.customer});

  final Future<void> Function(Customer customer) onSave;
  final Customer? customer;

  @override
  State<CustomerForm> createState() => _CustomerFormState();
}

class _CustomerFormState extends State<CustomerForm> {
  late final _name = TextEditingController(text: widget.customer?.name);
  late final _address = TextEditingController(text: widget.customer?.address);
  late final _phone = TextEditingController(text: widget.customer?.phone);

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() => widget.onSave(
    Customer(
      id: widget.customer?.id,
      name: _name.text.trim(),
      address: _address.text.trim(),
      phone: _phone.text.trim(),
    ),
  );

  @override
  Widget build(BuildContext context) => FormDialog(
    title: widget.customer == null ? 'Thêm khách hàng' : 'Sửa khách hàng',
    onSave: _save,
    children: [
      TextFormField(
        controller: _name,
        autofocus: true,
        decoration: const InputDecoration(labelText: 'Tên'),
        validator: requireText('Vui lòng nhập tên'),
      ),
      TextFormField(
        controller: _address,
        decoration: const InputDecoration(labelText: 'Địa chỉ'),
      ),
      TextFormField(
        controller: _phone,
        keyboardType: .phone,
        decoration: const InputDecoration(labelText: 'Số điện thoại'),
        validator: validateOptionalPhone,
      ),
    ],
  );
}

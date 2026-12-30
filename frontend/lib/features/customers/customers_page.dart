import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/app_data_view.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/load_view.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/initials_avatar.dart';
import '../../core/widgets/page_bar.dart';
import 'customer.dart';
import 'customer_form.dart';
import 'customer_repository.dart';
import 'customers_view_model.dart';

class CustomersPage extends StatefulWidget {
  const CustomersPage({super.key, required this.repository});

  final CustomerRepository repository;

  @override
  State<CustomersPage> createState() => _CustomersPageState();
}

class _CustomersPageState extends State<CustomersPage> {
  late final _model = CustomersViewModel(widget.repository)..load();

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  void _edit([Customer? customer]) => context.openForm(
    CustomerForm(customer: customer, onSave: widget.repository.save),
    successMessage: customer == null ? 'Đã thêm khách hàng' : 'Đã cập nhật khách hàng',
    onSaved: _model.load,
  );

  void _delete(Customer customer) => context.confirmDelete(
    'Xóa khách hàng "${customer.name}" và toàn bộ hóa đơn của khách hàng này?',
    delete: () => widget.repository.delete(customer.id!),
    onDone: _model.load,
  );

  @override
  Widget build(BuildContext context) => AppPage(
    title: 'Khách hàng',
    addLabel: 'Thêm khách hàng',
    onAdd: _edit,
    children: [
      Align(
        alignment: .centerLeft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: TextField(
            onChanged: _model.search,
            decoration: const InputDecoration(
              hintText: 'Tìm theo tên',
              prefixIcon: Icon(Icons.search),
            ),
          ),
        ),
      ),
      ListenableBuilder(
        listenable: _model,
        builder: (context, _) => LoadView(
          state: _model.state,
          onRetry: _model.load,
          builder: (customers) => Column(
            crossAxisAlignment: .stretch,
            spacing: 12,
            children: [
              AppDataView<Customer>(
                items: customers.items,
                emptyText: 'Không có khách hàng nào',
                onTap: (customer) => context.go('/customers/${customer.id}'),
                onEdit: _edit,
                onDelete: _delete,
                card: (c) => (
                  leading: InitialsAvatar(c.name),
                  title: Text(c.name, style: const TextStyle(fontWeight: .w600)),
                  subtitle: Text([c.phone, c.address].where((text) => text.isNotEmpty).join('\n')),
                ),
                columns: [
                  AppColumn('Mã', (c) => Text('${c.id}')),
                  AppColumn(
                    'Tên',
                    (c) => Row(
                      mainAxisSize: .min,
                      spacing: 12,
                      children: [
                        InitialsAvatar(c.name),
                        Text(c.name, style: const TextStyle(fontWeight: .w600)),
                      ],
                    ),
                  ),
                  AppColumn('Số điện thoại', (c) => Text(c.phone)),
                  AppColumn('Địa chỉ', (c) => Text(c.address)),
                ],
              ),
              PageBar(data: customers, onChanged: _model.goToPage),
            ],
          ),
        ),
      ),
    ],
  );
}

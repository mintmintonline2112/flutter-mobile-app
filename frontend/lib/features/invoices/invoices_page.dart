import 'package:material_ui/material_ui.dart';

import '../../core/state/load_view_model.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_data_view.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/load_view.dart';
import '../../core/widgets/page_bar.dart';
import '../../core/widgets/stat_cards.dart';
import '../customers/customer_repository.dart';
import 'due_badge.dart';
import 'invoice.dart';
import 'invoice_detail.dart';
import 'invoice_form.dart';
import 'invoice_repository.dart';
import 'invoice_search_bar.dart';
import 'invoices_view_model.dart';
import 'status_menu.dart';

class InvoicesPage extends StatefulWidget {
  const InvoicesPage({
    super.key,
    required this.customerId,
    required this.customers,
    required this.invoices,
  });

  final int customerId;
  final CustomerRepository customers;
  final InvoiceRepository invoices;

  @override
  State<InvoicesPage> createState() => _InvoicesPageState();
}

class _InvoicesPageState extends State<InvoicesPage> {
  late final _model = InvoicesViewModel(widget.customerId, widget.customers, widget.invoices)
    ..load();

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  void _edit([Invoice? invoice]) => context.openForm(
    InvoiceForm(invoice: invoice, onSave: _model.save),
    successMessage: invoice == null ? 'Đã thêm hóa đơn' : 'Đã cập nhật hóa đơn',
    onSaved: _model.load,
  );

  void _delete(Invoice invoice) => context.confirmDelete(
    'Xóa hóa đơn #${invoice.id}?',
    delete: () => _model.delete(invoice),
    onDone: _model.load,
  );

  Future<void> _changeStatus(Invoice invoice, InvoiceStatus status) async {
    var message = 'Hóa đơn #${invoice.id} chuyển sang ${status.value}';
    try {
      await _model.save(invoice.withStatus(status));
    } catch (e) {
      message = '$e';
    }
    if (!mounted) return;
    context.showMessage(message);
    _model.load();
  }

  void _showDetail(Invoice invoice) =>
      showDialog<void>(context: context, builder: (_) => InvoiceDetail(invoice));

  Widget _buildStatus(Invoice invoice) => Wrap(
    spacing: 8,
    runSpacing: 6,
    children: [
      StatusMenu(status: invoice.status, onChanged: (status) => _changeStatus(invoice, status)),
      if (invoice.daysLeft case final days?) DueBadge(days),
    ],
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _model,
    builder: (context, _) => AppPage(
      parentTitle: 'Khách hàng',
      title: switch (_model.state) {
        Loaded(:final data) => 'Hóa đơn của ${data.customer.name}',
        _ => 'Hóa đơn',
      },
      addLabel: 'Thêm hóa đơn',
      onAdd: _model.state is Loaded ? _edit : null,
      children: [
        if (_model.state case Loaded(data: (:final summary, customer: _, invoices: _)))
          StatCards([
            (
              label: 'Số hóa đơn',
              value: '${summary.count}',
              icon: Icons.receipt_long_outlined,
              tone: .plain,
            ),
            (
              label: 'Tổng tiền',
              value: summary.total.asMoney,
              icon: Icons.payments_outlined,
              tone: .brand,
            ),
          ]),
        InvoiceSearchBar(key: const ValueKey('search'), onChanged: _model.search),
        if (_model.state case Loaded(data: (:final invoices, customer: _, summary: _))
            when _model.isFiltering)
          Text(
            'Tìm thấy ${invoices.page.total} hóa đơn · ${invoices.amount.asMoney}',
            style: const TextStyle(fontWeight: .w600),
          ),
        LoadView(
          state: _model.state,
          onRetry: _model.load,
          builder: (data) => Column(
            crossAxisAlignment: .stretch,
            spacing: 12,
            children: [
              AppDataView<Invoice>(
                items: data.invoices.page.items,
                onTap: _showDetail,
                emptyText: 'Không có hóa đơn nào',
                onEdit: _edit,
                onDelete: _delete,
                card: (i) => (
                  leading: null,
                  title: Text(i.total.asMoney, style: const TextStyle(fontWeight: .w600)),
                  subtitle: Column(
                    crossAxisAlignment: .start,
                    spacing: 6,
                    children: [
                      Text('#${i.id} · ${i.created.asDate} · ${i.payment}'),
                      if (i.daysLeft != null) Text('Hạn thanh toán ${i.dueDate.asDate}'),
                      if (i.items.isNotEmpty) Text('${i.items.length} sản phẩm'),
                      _buildStatus(i),
                    ],
                  ),
                ),
                columns: [
                  AppColumn('Mã', (i) => Text('#${i.id}')),
                  AppColumn('Ngày tạo', (i) => Text(i.created.asDate)),
                  AppColumn(
                    'Hạn thanh toán',
                    (i) => Text(i.daysLeft == null ? '–' : i.dueDate.asDate),
                  ),
                  AppColumn('Thanh toán', (i) => Text(i.payment)),
                  AppColumn('Trạng thái', (i) => _buildStatus(i)),
                  AppColumn(
                    'Tổng tiền',
                    (i) => Text(i.total.asMoney, style: const TextStyle(fontWeight: .w600)),
                    numeric: true,
                  ),
                ],
              ),
              PageBar(data: data.invoices.page, onChanged: _model.goToPage),
            ],
          ),
        ),
      ],
    ),
  );
}

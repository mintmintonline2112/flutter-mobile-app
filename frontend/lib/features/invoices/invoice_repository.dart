import '../../core/api/api_client.dart';
import '../../core/api/page_data.dart';
import 'invoice.dart';

/// Một trang hóa đơn, kèm tổng tiền của mọi hóa đơn khớp bộ lọc.
typedef InvoicePage = ({PageData<Invoice> page, double amount});

class InvoiceRepository {
  const InvoiceRepository(this._api);

  final ApiClient _api;

  String _path(int customerId) => '/customers/$customerId/invoices';

  Future<InvoicePage> search(int customerId, InvoiceFilter filter, int page) => _api.getOne(
    _path(customerId),
    (json) => (
      page: PageData.fromJson(json['page'] as Json, Invoice.fromJson),
      amount: (json['amount'] as num).toDouble(),
    ),
    query: {...filter.toQuery(), 'page': '$page'},
  );

  Future<InvoiceSummary> summary(int customerId) =>
      _api.getOne('${_path(customerId)}/summary', InvoiceSummary.fromJson);

  Future<void> save(int customerId, Invoice invoice) =>
      _api.save(_path(customerId), invoice.id, invoice.toJson());

  Future<void> delete(int customerId, int id) => _api.delete(_path(customerId), id);
}

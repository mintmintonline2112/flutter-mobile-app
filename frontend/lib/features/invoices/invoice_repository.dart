import '../../core/api/api_client.dart';
import 'invoice.dart';

class InvoiceRepository {
  const InvoiceRepository(this._api);

  final ApiClient _api;

  String _path(int customerId) => '/customers/$customerId/invoices';

  Future<List<Invoice>> search(int customerId, InvoiceFilter filter) =>
      _api.getList(_path(customerId), Invoice.fromJson, query: filter.toQuery());

  Future<InvoiceSummary> summary(int customerId) =>
      _api.getOne('${_path(customerId)}/summary', InvoiceSummary.fromJson);

  Future<void> save(int customerId, Invoice invoice) =>
      _api.save(_path(customerId), invoice.id, invoice.toJson());

  Future<void> delete(int customerId, int id) => _api.delete(_path(customerId), id);
}

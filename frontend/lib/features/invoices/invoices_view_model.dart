import 'dart:async';

import '../../core/state/load_view_model.dart';
import '../customers/customer.dart';
import '../customers/customer_repository.dart';
import 'invoice.dart';
import 'invoice_repository.dart';

typedef InvoicesData = ({Customer customer, InvoiceSummary summary, InvoicePage invoices});

class InvoicesViewModel extends LoadViewModel<InvoicesData> with Paging {
  InvoicesViewModel(this._customerId, this._customers, this._invoices);

  final int _customerId;
  final CustomerRepository _customers;
  final InvoiceRepository _invoices;
  InvoiceFilter _filter = const InvoiceFilter();

  bool get isFiltering => _filter.isActive;

  @override
  Future<InvoicesData> fetch() async {
    try {
      final (customer, summary, invoices) = await (
        _customers.get(_customerId),
        _invoices.summary(_customerId),
        _invoices.search(_customerId, _filter, page),
      ).wait;
      return (customer: customer, summary: summary, invoices: invoices);
    } on ParallelWaitError<Object?, (AsyncError?, AsyncError?, AsyncError?)> catch (e) {
      final (first, second, third) = e.errors;
      throw (first ?? second ?? third)!.error; // lấy lỗi gốc để hiển thị
    }
  }

  void search(InvoiceFilter filter) {
    _filter = filter;
    searchChanged();
  }

  Future<void> save(Invoice invoice) => _invoices.save(_customerId, invoice);

  Future<void> delete(Invoice invoice) => _invoices.delete(_customerId, invoice.id!);
}

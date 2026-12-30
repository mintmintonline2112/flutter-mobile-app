import '../../core/api/page_data.dart';
import '../../core/state/load_view_model.dart';
import 'customer.dart';
import 'customer_repository.dart';

class CustomersViewModel extends LoadViewModel<PageData<Customer>> with Paging {
  CustomersViewModel(this._repository);

  final CustomerRepository _repository;
  String _keyword = '';

  @override
  Future<PageData<Customer>> fetch() => _repository.search(_keyword, page);

  void search(String keyword) {
    _keyword = keyword.trim();
    searchChanged();
  }
}

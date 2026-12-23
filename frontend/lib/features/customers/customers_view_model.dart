import '../../core/state/load_view_model.dart';
import 'customer.dart';
import 'customer_repository.dart';

class CustomersViewModel extends LoadViewModel<List<Customer>> {
  CustomersViewModel(this._repository);

  final CustomerRepository _repository;
  String _keyword = '';

  @override
  Future<List<Customer>> fetch() => _repository.search(_keyword);

  void search(String keyword) {
    _keyword = keyword.trim();
    loadLater();
  }
}

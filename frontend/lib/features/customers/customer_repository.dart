import '../../core/api/api_client.dart';
import '../../core/api/page_data.dart';
import 'customer.dart';

class CustomerRepository {
  const CustomerRepository(this._api);

  final ApiClient _api;
  static const _path = '/customers';

  Future<PageData<Customer>> search(String name, int page) =>
      _api.getPage(_path, Customer.fromJson, query: {'name': name, 'page': '$page'});

  Future<Customer> get(int id) => _api.getOne('$_path/$id', Customer.fromJson);

  Future<void> save(Customer customer) => _api.save(_path, customer.id, customer.toJson());

  Future<void> delete(int id) => _api.delete(_path, id);
}

import '../../core/api/api_client.dart';
import '../../core/state/load_view_model.dart';
import 'dashboard.dart';

class DashboardViewModel extends LoadViewModel<Dashboard> {
  DashboardViewModel(this._api);

  final ApiClient _api;

  @override
  Future<Dashboard> fetch() => _api.getOne('/dashboard', Dashboard.fromJson);
}

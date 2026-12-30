import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/api/api_client.dart';
import 'core/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await loadThemeMode();
  runApp(App(api: ApiClient()));
}

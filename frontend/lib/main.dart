import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/api/api_client.dart';

void main() => runApp(App(api: ApiClient()));

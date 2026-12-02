import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'config/api_config.dart';
import 'data/services/api_client.dart';

void main() {
  runApp(BibliotecaApp(api: ApiClient(baseUrl: urlDaApi())));
}

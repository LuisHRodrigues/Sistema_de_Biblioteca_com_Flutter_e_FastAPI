import 'package:flutter/foundation.dart';

/// Endereço da API. Pode ser trocado com --dart-define=API_URL=http://...
///
/// Sem o define: no emulador Android, 10.0.2.2 é o "localhost" do computador.
String urlDaApi() {
  const definida = String.fromEnvironment('API_URL');
  if (definida.isNotEmpty) return definida;
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    return 'http://10.0.2.2:8000';
  }
  return 'http://localhost:8000';
}

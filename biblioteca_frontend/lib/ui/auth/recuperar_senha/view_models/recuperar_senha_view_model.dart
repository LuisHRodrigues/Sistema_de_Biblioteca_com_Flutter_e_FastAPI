import 'package:material_ui/material_ui.dart';

import '../../../../data/repositories/auth_repository.dart';
import '../../../../data/services/api_client.dart';

class RecuperarSenhaViewModel extends ChangeNotifier {
  RecuperarSenhaViewModel({required this._auth});

  final AuthRepository _auth;
  final email = TextEditingController();

  /// Chave do Form da tela: `validate()` roda os validadores de cada campo.
  final formKey = GlobalKey<FormState>();

  bool _carregando = false;
  bool _enviado = false;
  String? _erro;

  bool get carregando => _carregando;
  bool get enviado => _enviado;
  String? get erro => _erro;

  Future<void> enviar() async {
    if (formKey.currentState?.validate() == false) return;
    _carregando = true;
    _erro = null;
    notifyListeners();
    try {
      await _auth.recuperarSenha(email.text);
      _enviado = true;
    } on ApiException catch (e) {
      _erro = e.mensagem;
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    email.dispose();
    super.dispose();
  }
}

import 'package:material_ui/material_ui.dart';

import '../../../../data/repositories/auth_repository.dart';
import '../../../../data/services/api_client.dart';
import '../../../core/sessao/sessao_view_model.dart';

class LoginViewModel extends ChangeNotifier {
  LoginViewModel({required this._auth, required this._sessao});

  final AuthRepository _auth;
  final SessaoViewModel _sessao;

  final email = TextEditingController();
  final senha = TextEditingController();

  bool _carregando = false;
  String? _erro;

  bool get carregando => _carregando;
  String? get erro => _erro;

  Future<void> entrar() async {
    if (email.text.trim().isEmpty || senha.text.isEmpty) {
      _erro = 'Informe e-mail e senha';
      notifyListeners();
      return;
    }
    _carregando = true;
    _erro = null;
    notifyListeners();
    try {
      final usuario = await _auth.entrar(email.text, senha.text);
      _sessao.entrou(usuario);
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
    senha.dispose();
    super.dispose();
  }
}

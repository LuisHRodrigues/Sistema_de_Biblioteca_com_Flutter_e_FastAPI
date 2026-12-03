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

  /// Chave do Form da tela: `validate()` roda os validadores de cada campo.
  final formKey = GlobalKey<FormState>();

  bool _carregando = false;
  bool _senhaVisivel = false;
  String? _erro;

  bool get carregando => _carregando;
  bool get senhaVisivel => _senhaVisivel;

  void alternarSenhaVisivel() {
    _senhaVisivel = !_senhaVisivel;
    notifyListeners();
  }

  String? get erro => _erro;

  Future<void> entrar() async {
    if (formKey.currentState?.validate() == false) return;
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

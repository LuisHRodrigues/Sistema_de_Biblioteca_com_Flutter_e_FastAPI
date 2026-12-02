import 'package:material_ui/material_ui.dart';

import '../../../data/repositories/auth_repository.dart';
import '../../../domain/models/usuario.dart';

/// Quem está logado. O app troca de área (login, cliente, bibliotecário) ouvindo esta classe.
class SessaoViewModel extends ChangeNotifier {
  SessaoViewModel(this._auth);

  final AuthRepository _auth;
  Usuario? _usuario;
  bool _restaurando = false;

  Usuario? get usuario => _usuario;

  /// true enquanto lê a sessão guardada no aparelho, ao abrir o app.
  bool get restaurando => _restaurando;

  Future<void> restaurar() async {
    _restaurando = true;
    notifyListeners();
    try {
      _usuario = await _auth.restaurar();
    } finally {
      _restaurando = false;
      notifyListeners();
    }
  }

  void entrou(Usuario usuario) {
    _usuario = usuario;
    notifyListeners();
  }

  Future<void> sair() async {
    if (_usuario == null) return;
    _usuario = null;
    notifyListeners();
    await _auth.sair();
  }
}

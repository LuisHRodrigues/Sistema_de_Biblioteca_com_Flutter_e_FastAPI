import 'package:material_ui/material_ui.dart';

import '../../../data/repositories/auth_repository.dart';
import '../../../domain/models/usuario.dart';

/// Quem está logado. O app troca de área (login, cliente, bibliotecário) ouvindo esta classe.
class SessaoViewModel extends ChangeNotifier {
  SessaoViewModel(this._auth);

  final AuthRepository _auth;
  Usuario? _usuario;

  Usuario? get usuario => _usuario;

  void entrou(Usuario usuario) {
    _usuario = usuario;
    notifyListeners();
  }

  void sair() {
    _auth.sair();
    _usuario = null;
    notifyListeners();
  }
}

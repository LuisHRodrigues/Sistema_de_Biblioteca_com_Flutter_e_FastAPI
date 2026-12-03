import 'package:material_ui/material_ui.dart';

import '../../../../data/repositories/emprestimo_repository.dart';
import '../../../../data/services/api_client.dart';
import '../../../../data/services/aviso_de_mudancas.dart';
import '../../../../domain/models/painel.dart';
import '../../../../domain/models/usuario.dart';
import '../../../core/sessao/sessao_view_model.dart';
import '../../../core/view_models/recarrega_com_mudancas.dart';

class InicioViewModel extends ChangeNotifier with RecarregaComMudancas {
  InicioViewModel({
    required this._sessao,
    required this._emprestimos,
    AvisoDeMudancas? avisos,
  }) {
    recarregarQuandoMudar(avisos, carregar);
  }

  final SessaoViewModel _sessao;
  final EmprestimoRepository _emprestimos;

  Painel? _painel;
  bool _carregando = false;
  String? _erro;

  Usuario? get usuario => _sessao.usuario;
  Painel? get painel => _painel;
  bool get carregando => _carregando;
  String? get erro => _erro;

  Future<void> carregar() async {
    _carregando = true;
    _erro = null;
    notifyListeners();
    try {
      _painel = await _emprestimos.painel();
    } on ApiException catch (e) {
      _erro = e.mensagem;
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  Future<void> sair() => _sessao.sair();
}

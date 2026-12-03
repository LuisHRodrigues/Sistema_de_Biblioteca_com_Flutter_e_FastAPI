import 'package:material_ui/material_ui.dart';

import '../../../../data/repositories/emprestimo_repository.dart';
import '../../../../data/repositories/multa_repository.dart';
import '../../../../data/services/api_client.dart';
import '../../../../data/services/aviso_de_mudancas.dart';
import '../../../../domain/models/emprestimo.dart';
import '../../../../domain/models/multa.dart';
import '../../../../domain/models/usuario.dart';
import '../../../core/sessao/sessao_view_model.dart';
import '../../../core/view_models/recarrega_com_mudancas.dart';

/// Conta do cliente: multas pendentes e histórico de empréstimos.
class ContaViewModel extends ChangeNotifier with RecarregaComMudancas {
  ContaViewModel({
    required this._sessao,
    required this._multas,
    required this._emprestimos,
    AvisoDeMudancas? avisos,
  }) {
    recarregarQuandoMudar(avisos, carregar);
  }

  final SessaoViewModel _sessao;
  final MultaRepository _multas;
  final EmprestimoRepository _emprestimos;

  List<Multa> _pendentes = [];
  List<Emprestimo> _historico = [];
  bool _carregando = false;
  String? _erro;

  Usuario? get usuario => _sessao.usuario;
  List<Multa> get pendentes => _pendentes;
  List<Emprestimo> get historico => _historico;
  bool get carregando => _carregando;
  String? get erro => _erro;

  Future<void> carregar() async {
    _carregando = true;
    _erro = null;
    notifyListeners();
    try {
      final r = await Future.wait([
        _multas.minhasMultas(apenasPendentes: true),
        _emprestimos.meusEmprestimos(),
      ]);
      _pendentes = r[0] as List<Multa>;
      _historico =
          r[1]
              as List<Emprestimo>; // a API já devolve os mais recentes primeiro
    } on ApiException catch (e) {
      _erro = e.mensagem;
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  Future<void> sair() => _sessao.sair();
}

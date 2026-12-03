import 'package:material_ui/material_ui.dart';

import '../../../../data/repositories/emprestimo_repository.dart';
import '../../../../data/services/api_client.dart';
import '../../../../data/services/aviso_de_mudancas.dart';
import '../../../../domain/models/emprestimo.dart';
import '../../../../domain/models/regras.dart';
import '../../../core/view_models/recarrega_com_mudancas.dart';

/// "Meus empréstimos": livros que estão com o cliente agora.
class EmprestimosViewModel extends ChangeNotifier with RecarregaComMudancas {
  EmprestimosViewModel({required this._emprestimos, AvisoDeMudancas? avisos}) {
    recarregarQuandoMudar(avisos, carregar);
  }

  final EmprestimoRepository _emprestimos;

  List<Emprestimo> _abertos = [];
  Regras _regras = Regras.padrao;
  bool _carregando = false;
  String? _erro;
  final Set<int> _renovando = {};

  List<Emprestimo> get abertos => _abertos;
  Regras get regras => _regras;
  bool get carregando => _carregando;
  String? get erro => _erro;
  bool renovando(int id) => _renovando.contains(id);

  Future<void> carregar() async {
    _carregando = true;
    _erro = null;
    notifyListeners();
    try {
      final resultados = await Future.wait([
        _emprestimos.meusEmprestimos(apenasAbertos: true),
        _emprestimos.regras(),
      ]);
      _abertos = [...resultados[0] as List<Emprestimo>]
        ..sort((a, b) => a.id.compareTo(b.id));
      _regras = resultados[1] as Regras;
    } on ApiException catch (e) {
      _erro = e.mensagem;
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  /// Renova e devolve a mensagem para o cliente (nova data ou o motivo da recusa).
  Future<String> renovar(Emprestimo emprestimo) async {
    _renovando.add(emprestimo.id);
    notifyListeners();
    try {
      final renovado = await _emprestimos.renovar(emprestimo.id);
      await carregar();
      final d = renovado.dataPrevista;
      return 'Renovado. Devolva até ${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}';
    } on ApiException catch (e) {
      return e.mensagem;
    } finally {
      _renovando.remove(emprestimo.id);
      notifyListeners();
    }
  }
}

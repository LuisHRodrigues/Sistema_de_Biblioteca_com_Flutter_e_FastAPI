import 'package:material_ui/material_ui.dart';

import '../../../../data/repositories/emprestimo_repository.dart';
import '../../../../data/services/api_client.dart';
import '../../../../data/services/aviso_de_mudancas.dart';
import '../../../../domain/models/devolucao.dart';
import '../../../../domain/models/emprestimo.dart';
import '../../../core/view_models/recarrega_com_mudancas.dart';

/// Registrar devolução: pelo código digitado ou escolhendo um empréstimo ativo.
class DevolverViewModel extends ChangeNotifier with RecarregaComMudancas {
  DevolverViewModel({required this._emprestimos, AvisoDeMudancas? avisos}) {
    recarregarQuandoMudar(avisos, carregar);
  }

  final EmprestimoRepository _emprestimos;
  final codigo = TextEditingController();

  /// Chave do Form da tela: `validate()` roda os validadores de cada campo.
  final formKey = GlobalKey<FormState>();

  Devolucao? _resultado;
  bool _registrando = false;
  String? _erro;

  List<Emprestimo> _ativos = [];
  bool _carregando = false;
  String? _erroLista;

  Devolucao? get resultado => _resultado;
  bool get registrando => _registrando;
  String? get erro => _erro;

  /// Empréstimos ativos: atrasados primeiro, depois pela data de devolução.
  List<Emprestimo> get ativos => _ativos;
  bool get carregando => _carregando;
  String? get erroLista => _erroLista;

  Future<void> carregar() async {
    _carregando = true;
    _erroLista = null;
    notifyListeners();
    try {
      final lista = await _emprestimos.abertos();
      _ativos = lista
        ..sort((a, b) {
          if (a.atrasado != b.atrasado) return a.atrasado ? -1 : 1;
          return a.dataPrevista.compareTo(b.dataPrevista);
        });
    } on ApiException catch (e) {
      _erroLista = e.mensagem;
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  /// Botão "Confirmar devolução": usa o código digitado.
  Future<void> registrar() async {
    if (formKey.currentState?.validate() == false) return;
    final texto = codigo.text.trim().toUpperCase();
    if (texto.isEmpty) return;
    if (await _devolver(texto)) codigo.clear();
  }

  /// Card da lista, depois de confirmar no pop-up.
  Future<void> devolverEmprestimo(Emprestimo emprestimo) =>
      _devolver(emprestimo.exemplarCodigo);

  Future<bool> _devolver(String exemplar) async {
    _registrando = true;
    _erro = null;
    _resultado = null;
    notifyListeners();
    try {
      _resultado = await _emprestimos.devolverPorExemplar(exemplar);
      _ativos = [
        for (final e in _ativos)
          if (e.exemplarCodigo != exemplar) e,
      ];
      return true;
    } on ApiException catch (e) {
      _erro = e.status == 404
          ? 'Nenhum empréstimo aberto para o exemplar $exemplar'
          : e.mensagem;
      return false;
    } finally {
      _registrando = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    codigo.dispose();
    super.dispose();
  }
}

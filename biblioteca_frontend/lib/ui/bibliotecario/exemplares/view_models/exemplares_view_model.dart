import 'package:material_ui/material_ui.dart';

import '../../../../data/repositories/acervo_repository.dart';
import '../../../../data/services/api_client.dart';
import '../../../../data/services/aviso_de_mudancas.dart';
import '../../../../domain/models/exemplar.dart';
import '../../../../domain/models/livro.dart';
import '../../../core/view_models/recarrega_com_mudancas.dart';

/// Gerenciar os exemplares de um livro.
class ExemplaresViewModel extends ChangeNotifier with RecarregaComMudancas {
  ExemplaresViewModel({
    required this._acervo,
    required this._livro,
    AvisoDeMudancas? avisos,
  }) {
    recarregarQuandoMudar(avisos, carregar);
  }

  final AcervoRepository _acervo;

  Livro _livro;
  List<Exemplar> _exemplares = [];
  bool _carregando = false;
  String? _erro;

  Livro get livro => _livro;
  List<Exemplar> get exemplares => _exemplares;
  bool get carregando => _carregando;
  String? get erro => _erro;
  int get disponiveis => _exemplares.where((e) => e.disponivel).length;

  Future<void> carregar() async {
    _carregando = true;
    _erro = null;
    notifyListeners();
    try {
      final r = await Future.wait([
        _acervo.detalharLivro(_livro.isbn),
        _acervo.listarExemplares(_livro.isbn),
      ]);
      _livro = r[0] as Livro;
      _exemplares = r[1] as List<Exemplar>;
    } on ApiException catch (e) {
      _erro = e.mensagem;
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  Future<String?> adicionar({String? codigo, String? localizacao}) => _acao(
    () => _acervo.adicionarExemplar(
      _livro.isbn,
      codigo: codigo,
      localizacao: localizacao,
    ),
  );

  Future<String?> mudarStatus(Exemplar e, StatusExemplar status) =>
      _acao(() => _acervo.atualizarExemplar(e.codigo, status: status));

  Future<String?> mudarLocalizacao(Exemplar e, String localizacao) => _acao(
    () => _acervo.atualizarExemplar(e.codigo, localizacao: localizacao),
  );

  Future<String?> remover(Exemplar e) =>
      _acao(() => _acervo.removerExemplar(e.codigo));

  /// Executa a ação e recarrega. Devolve a mensagem de erro, ou null se deu certo.
  Future<String?> _acao(Future<void> Function() acao) async {
    try {
      await acao();
      await carregar();
      return null;
    } on ApiException catch (e) {
      return e.mensagem;
    }
  }
}

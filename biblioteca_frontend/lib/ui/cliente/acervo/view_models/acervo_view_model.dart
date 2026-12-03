import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../data/repositories/acervo_repository.dart';
import '../../../../data/services/api_client.dart';
import '../../../../data/services/aviso_de_mudancas.dart';
import '../../../../domain/models/livro.dart';
import '../../../core/view_models/recarrega_com_mudancas.dart';

enum FiltroAcervo { todos, disponiveis, autor }

class AcervoViewModel extends ChangeNotifier with RecarregaComMudancas {
  AcervoViewModel({required this._acervo, AvisoDeMudancas? avisos}) {
    recarregarQuandoMudar(avisos, carregar);
  }

  final AcervoRepository _acervo;
  final busca = TextEditingController();
  Timer? _espera;

  List<Livro> _livros = [];
  FiltroAcervo _filtro = FiltroAcervo.todos;
  bool _carregando = false;
  String? _erro;

  bool get carregando => _carregando;
  String? get erro => _erro;
  FiltroAcervo get filtro => _filtro;

  /// "Disponíveis" esconde os indisponíveis; "Autor" ordena por autor.
  List<Livro> get livros {
    final lista = _filtro == FiltroAcervo.disponiveis
        ? _livros.where((l) => l.disponivel).toList()
        : [..._livros];
    if (_filtro == FiltroAcervo.autor) {
      lista.sort((a, b) => a.autor.compareTo(b.autor));
    }
    return lista;
  }

  /// Índice fixo de cada livro (para a cor da capa não mudar ao filtrar).
  int indiceDe(Livro livro) => _livros.indexOf(livro);

  Future<void> carregar() async {
    _carregando = true;
    _erro = null;
    notifyListeners();
    try {
      _livros = await _acervo.listarLivros(busca: busca.text.trim());
    } on ApiException catch (e) {
      _erro = e.mensagem;
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  /// Busca no servidor 300 ms depois que a pessoa para de digitar.
  void aoDigitar(String _) {
    _espera?.cancel();
    _espera = Timer(const Duration(milliseconds: 300), carregar);
  }

  void escolherFiltro(FiltroAcervo filtro) {
    _filtro = filtro;
    notifyListeners();
  }

  @override
  void dispose() {
    _espera?.cancel();
    busca.dispose();
    super.dispose();
  }
}

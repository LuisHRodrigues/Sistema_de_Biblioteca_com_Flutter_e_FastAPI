import 'package:material_ui/material_ui.dart';

import '../../../../data/repositories/acervo_repository.dart';
import '../../../../data/repositories/reserva_repository.dart';
import '../../../../data/services/api_client.dart';
import '../../../../data/services/aviso_de_mudancas.dart';
import '../../../../domain/models/exemplar.dart';
import '../../../../domain/models/livro.dart';
import '../../../core/view_models/recarrega_com_mudancas.dart';

/// Detalhe de um livro para o cliente: dados, exemplares e reserva.
class LivroViewModel extends ChangeNotifier with RecarregaComMudancas {
  LivroViewModel({
    required this._acervo,
    required this._reservas,
    required this._livro,
    AvisoDeMudancas? avisos,
  }) {
    recarregarQuandoMudar(avisos, carregar);
  }

  final AcervoRepository _acervo;
  final ReservaRepository _reservas;

  Livro _livro;
  List<Exemplar> _exemplares = [];
  bool _carregando = false;
  bool _reservando = false;
  String? _erro;

  Livro get livro => _livro;
  List<Exemplar> get exemplares => _exemplares;
  bool get carregando => _carregando;
  bool get reservando => _reservando;
  String? get erro => _erro;

  Future<void> carregar() async {
    _carregando = true;
    _erro = null;
    notifyListeners();
    try {
      final resultados = await Future.wait([
        _acervo.detalharLivro(_livro.isbn),
        _acervo.listarExemplares(_livro.isbn),
      ]);
      _livro = resultados[0] as Livro;
      _exemplares = resultados[1] as List<Exemplar>;
    } on ApiException catch (e) {
      _erro = e.mensagem;
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  /// Devolve a mensagem para mostrar ao cliente.
  Future<String> reservar() async {
    _reservando = true;
    notifyListeners();
    try {
      final reserva = await _reservas.reservar(_livro.isbn);
      await carregar();
      return 'Reserva feita. Você é o ${reserva.posicao ?? 1}º da fila.';
    } on ApiException catch (e) {
      return e.mensagem;
    } finally {
      _reservando = false;
      notifyListeners();
    }
  }
}

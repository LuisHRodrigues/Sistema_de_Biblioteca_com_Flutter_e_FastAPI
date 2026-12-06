import 'package:material_ui/material_ui.dart';

import '../../../../data/repositories/reserva_repository.dart';
import '../../../../data/services/api_client.dart';
import '../../../../data/services/aviso_de_mudancas.dart';
import '../../../../domain/models/reserva.dart';
import '../../../core/view_models/recarrega_com_mudancas.dart';

class ReservasViewModel extends ChangeNotifier with RecarregaComMudancas {
  ReservasViewModel({required this._reservas, AvisoDeMudancas? avisos}) {
    recarregarQuandoMudar(avisos, carregar);
  }

  final ReservaRepository _reservas;

  List<Reserva> _todas = [];
  bool _carregando = false;
  String? _erro;
  final Set<int> _cancelando = {};

  bool get carregando => _carregando;
  String? get erro => _erro;
  bool cancelando(int id) => _cancelando.contains(id);

  /// Em aberto, da mais antiga para a mais nova.
  List<Reserva> get emAberto => _todas.where((r) => r.status.emAberto).toList();

  /// Encerradas: atendidas e canceladas.
  List<Reserva> get anteriores =>
      _todas.where((r) => !r.status.emAberto).toList();

  Future<void> carregar() async {
    _carregando = true;
    _erro = null;
    notifyListeners();
    try {
      final lista = await _reservas.minhasReservas();
      // A API manda as mais novas primeiro; ordena da mais antiga.
      _todas = [...lista]..sort((a, b) => a.id.compareTo(b.id));
    } on ApiException catch (e) {
      _erro = e.mensagem;
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  Future<String?> cancelar(Reserva reserva) async {
    _cancelando.add(reserva.id);
    notifyListeners();
    try {
      await _reservas.cancelar(reserva.id);
      await carregar();
      return null;
    } on ApiException catch (e) {
      return e.mensagem;
    } finally {
      _cancelando.remove(reserva.id);
      notifyListeners();
    }
  }
}

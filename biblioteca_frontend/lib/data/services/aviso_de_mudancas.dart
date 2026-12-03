import 'dart:async';

/// Avisa o app de que algum dado mudou no servidor.
///
/// O [ApiClient] chama [avisar] depois de cada POST, PATCH ou DELETE que deu
/// certo (empréstimo, devolução, reserva, cadastro...). As telas abertas
/// ouvem o [stream] e recarregam, sem o usuário precisar atualizar a página.
class AvisoDeMudancas {
  final _controle = StreamController<void>.broadcast();

  Stream<void> get stream => _controle.stream;

  void avisar() {
    if (!_controle.isClosed) _controle.add(null);
  }

  Future<void> fechar() => _controle.close();
}

import 'dart:async';

/// Avisa que algum dado mudou no servidor.
///
/// O [ApiClient] chama [avisar] após cada alteração; as telas abertas
/// escutam o [stream] e recarregam.
class AvisoDeMudancas {
  final _controle = StreamController<void>.broadcast();

  Stream<void> get stream => _controle.stream;

  void avisar() {
    if (!_controle.isClosed) _controle.add(null);
  }

  Future<void> fechar() => _controle.close();
}

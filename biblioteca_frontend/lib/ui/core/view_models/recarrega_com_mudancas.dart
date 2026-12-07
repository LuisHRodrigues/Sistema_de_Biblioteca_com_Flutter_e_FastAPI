import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../data/services/aviso_de_mudancas.dart';

/// Recarrega a tela quando outra tela altera algum dado.
///
/// Avisos seguidos viram uma recarga só.
mixin RecarregaComMudancas on ChangeNotifier {
  StreamSubscription<void>? _inscricao;
  Timer? _espera;

  static const _juntarAvisosEm = Duration(milliseconds: 300);

  void recarregarQuandoMudar(
    AvisoDeMudancas? avisos,
    Future<void> Function() recarregar,
  ) {
    _inscricao = avisos?.stream.listen((_) {
      _espera?.cancel();
      _espera = Timer(_juntarAvisosEm, recarregar);
    });
  }

  @override
  void dispose() {
    _espera?.cancel();
    _inscricao?.cancel();
    super.dispose();
  }
}

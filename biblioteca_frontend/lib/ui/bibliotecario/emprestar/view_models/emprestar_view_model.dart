import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../data/repositories/acervo_repository.dart';
import '../../../../data/repositories/emprestimo_repository.dart';
import '../../../../data/services/api_client.dart';
import '../../../../data/services/aviso_de_mudancas.dart';
import '../../../../domain/models/cliente_resumo.dart';
import '../../../../domain/models/exemplar.dart';
import '../../../../domain/models/regras.dart';
import '../../../core/view_models/recarrega_com_mudancas.dart';

/// Realizar empréstimo: escolher cliente, ler o código do exemplar e confirmar.
class EmprestarViewModel extends ChangeNotifier with RecarregaComMudancas {
  EmprestarViewModel({
    required this._acervo,
    required this._emprestimos,
    DateTime Function()? hoje,
    AvisoDeMudancas? avisos,
  }) : _hoje = hoje ?? DateTime.now {
    // Se um exemplar já está na tela, confere de novo se ainda está disponível.
    recarregarQuandoMudar(avisos, () async {
      if (_exemplar != null) await buscarExemplar();
    });
  }

  final AcervoRepository _acervo;
  final EmprestimoRepository _emprestimos;
  final DateTime Function() _hoje;

  final codigo = TextEditingController();
  Timer? _espera;

  ClienteResumo? _cliente;
  Exemplar? _exemplar;
  Regras _regras = Regras.padrao;
  bool _buscando = false;
  bool _confirmando = false;
  String? _erroExemplar;

  ClienteResumo? get cliente => _cliente;
  Exemplar? get exemplar => _exemplar;
  bool get buscando => _buscando;
  bool get confirmando => _confirmando;
  String? get erroExemplar => _erroExemplar;

  DateTime get dataPrevista {
    final h = _hoje();
    return DateTime(h.year, h.month, h.day + _regras.prazoEmprestimoDias);
  }

  bool get podeConfirmar =>
      _cliente != null &&
      _exemplar != null &&
      _exemplar!.disponivel &&
      _cliente!.multasPendentes == 0;

  Future<void> iniciar() async {
    try {
      _regras = await _emprestimos.regras();
      notifyListeners();
    } on ApiException {
      // Sem /config, a tela usa o prazo padrão (14 dias).
    }
  }

  void escolherCliente(ClienteResumo cliente) {
    _cliente = cliente;
    notifyListeners();
  }

  void aoDigitarCodigo(String _) {
    _espera?.cancel();
    _espera = Timer(const Duration(milliseconds: 400), buscarExemplar);
  }

  Future<void> buscarExemplar() async {
    final texto = codigo.text.trim().toUpperCase();
    _exemplar = null;
    _erroExemplar = null;
    if (texto.isEmpty) {
      notifyListeners();
      return;
    }
    _buscando = true;
    notifyListeners();
    try {
      _exemplar = await _acervo.consultarExemplar(texto);
    } on ApiException catch (e) {
      _erroExemplar = e.status == 404
          ? 'Nenhum exemplar com o código $texto'
          : e.mensagem;
    } finally {
      _buscando = false;
      notifyListeners();
    }
  }

  /// Devolve a mensagem para o bibliotecário. Em caso de sucesso, limpa a tela.
  Future<String> confirmar() async {
    _confirmando = true;
    notifyListeners();
    try {
      final e = await _emprestimos.realizar(
        clienteId: _cliente!.cliente.id,
        exemplarCodigo: _exemplar!.codigo,
      );
      final nome = _cliente!.cliente.primeiroNome;
      _cliente = null;
      _exemplar = null;
      codigo.clear();
      return 'Empréstimo de ${e.titulo} registrado para $nome';
    } on ApiException catch (e) {
      return switch (e.codigo) {
        'exemplar_indisponivel' => '${e.mensagem}.',
        _ => e.mensagem,
      };
    } finally {
      _confirmando = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _espera?.cancel();
    codigo.dispose();
    super.dispose();
  }
}

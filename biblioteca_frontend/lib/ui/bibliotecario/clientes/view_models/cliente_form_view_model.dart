import 'package:material_ui/material_ui.dart';

import '../../../../data/repositories/cliente_repository.dart';
import '../../../../data/services/api_client.dart';
import '../../../../domain/models/usuario.dart';

/// Cadastro (sem [cliente]) ou edição (com [cliente]) de um cliente.
class ClienteFormViewModel extends ChangeNotifier {
  ClienteFormViewModel({required this._clientes, this.cliente}) {
    nome.text = cliente?.nome ?? '';
    email.text = cliente?.email ?? '';
    cpf.text = cliente?.cpf ?? '';
    telefone.text = cliente?.telefone ?? '';
  }

  final ClienteRepository _clientes;
  final Usuario? cliente;

  final nome = TextEditingController();
  final email = TextEditingController();
  final cpf = TextEditingController();
  final telefone = TextEditingController();
  final senha = TextEditingController();

  bool _salvando = false;
  String? _erro;

  bool get editando => cliente != null;
  bool get salvando => _salvando;
  String? get erro => _erro;

  /// Devolve true se salvou.
  Future<bool> salvar() async {
    if (nome.text.trim().isEmpty ||
        email.text.trim().isEmpty ||
        (!editando && senha.text.length < 6)) {
      _erro = editando
          ? 'Preencha nome e e-mail'
          : 'Preencha todos os campos (senha com 6 ou mais caracteres)';
      notifyListeners();
      return false;
    }
    return _executar(() async {
      if (editando) {
        await _clientes.atualizar(
          cliente!.id,
          nome: nome.text.trim(),
          email: email.text.trim(),
          telefone: telefone.text.trim(),
          senha: senha.text,
        );
      } else {
        await _clientes.criar(
          nome: nome.text.trim(),
          email: email.text.trim(),
          senha: senha.text,
          cpf: cpf.text.trim(),
          telefone: telefone.text.trim(),
        );
      }
    });
  }

  Future<bool> remover() => _executar(() => _clientes.remover(cliente!.id));

  Future<bool> _executar(Future<void> Function() acao) async {
    _salvando = true;
    _erro = null;
    notifyListeners();
    try {
      await acao();
      return true;
    } on ApiException catch (e) {
      _erro = e.mensagem;
      return false;
    } finally {
      _salvando = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    for (final c in [nome, email, cpf, telefone, senha]) {
      c.dispose();
    }
    super.dispose();
  }
}

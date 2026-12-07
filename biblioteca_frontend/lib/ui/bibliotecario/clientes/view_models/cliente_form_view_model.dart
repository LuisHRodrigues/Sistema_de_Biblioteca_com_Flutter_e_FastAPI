import 'package:material_ui/material_ui.dart';

import '../../../../data/repositories/cliente_repository.dart';
import '../../../../data/services/api_client.dart';
import '../../../../domain/models/usuario.dart';
import '../../../core/mascaras.dart';

/// Cadastro de cliente, ou edição se [cliente] for informado.
class ClienteFormViewModel extends ChangeNotifier {
  ClienteFormViewModel({required this._clientes, this.cliente}) {
    nome.text = cliente?.nome ?? '';
    email.text = cliente?.email ?? '';
    cpf.text = formatarCpf(cliente?.cpf ?? '');
    telefone.text = formatarTelefone(cliente?.telefone ?? '');
  }

  final ClienteRepository _clientes;
  final Usuario? cliente;

  final nome = TextEditingController();
  final email = TextEditingController();
  final cpf = TextEditingController();
  final telefone = TextEditingController();
  final senha = TextEditingController();

  /// Chave do formulário, usada para validar os campos.
  final formKey = GlobalKey<FormState>();

  bool _salvando = false;
  String? _erro;

  bool get editando => cliente != null;
  bool get salvando => _salvando;
  String? get erro => _erro;

  /// Devolve true se salvou.
  Future<bool> salvar() async {
    if (formKey.currentState?.validate() == false) return false;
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

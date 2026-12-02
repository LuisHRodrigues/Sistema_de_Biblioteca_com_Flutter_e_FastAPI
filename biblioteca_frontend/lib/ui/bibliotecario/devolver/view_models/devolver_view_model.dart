import 'package:material_ui/material_ui.dart';

import '../../../../data/repositories/emprestimo_repository.dart';
import '../../../../data/services/api_client.dart';
import '../../../../domain/models/devolucao.dart';

class DevolverViewModel extends ChangeNotifier {
  DevolverViewModel({required this._emprestimos});

  final EmprestimoRepository _emprestimos;
  final codigo = TextEditingController();

  /// Chave do Form da tela: `validate()` roda os validadores de cada campo.
  final formKey = GlobalKey<FormState>();

  Devolucao? _resultado;
  bool _registrando = false;
  String? _erro;

  Devolucao? get resultado => _resultado;
  bool get registrando => _registrando;
  String? get erro => _erro;

  /// Registra a devolução pelo código digitado (ou lido pela câmera).
  Future<void> registrar([String? lido]) async {
    if (lido != null) codigo.text = lido;
    if (formKey.currentState?.validate() == false) return;
    final texto = codigo.text.trim().toUpperCase();
    if (texto.isEmpty) return;
    _registrando = true;
    _erro = null;
    _resultado = null;
    notifyListeners();
    try {
      _resultado = await _emprestimos.devolverPorExemplar(texto);
    } on ApiException catch (e) {
      _erro = e.status == 404
          ? 'Nenhum empréstimo aberto para o exemplar $texto'
          : e.mensagem;
    } finally {
      _registrando = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    codigo.dispose();
    super.dispose();
  }
}

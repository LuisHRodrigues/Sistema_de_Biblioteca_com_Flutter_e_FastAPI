import 'package:material_ui/material_ui.dart';

import '../../../../data/repositories/acervo_repository.dart';
import '../../../../data/services/api_client.dart';
import '../../../../domain/models/livro.dart';
import '../../../core/formatadores.dart';

/// Cadastrar livro (com «include» Validar ISBN) e já criar os primeiros exemplares.
class CadastrarLivroViewModel extends ChangeNotifier {
  CadastrarLivroViewModel({required this._acervo}) {
    isbn.addListener(notifyListeners);
  }

  final AcervoRepository _acervo;

  final isbn = TextEditingController();
  final titulo = TextEditingController();
  final autor = TextEditingController();
  final editora = TextEditingController();
  final ano = TextEditingController();

  /// Chave do Form da tela: `validate()` roda os validadores de cada campo.
  final formKey = GlobalKey<FormState>();

  int _exemplaresIniciais = 1;
  bool _salvando = false;
  String? _erro;

  int get exemplaresIniciais => _exemplaresIniciais;
  bool get salvando => _salvando;
  String? get erro => _erro;

  /// null enquanto o campo está vazio.
  bool? get isbnValido =>
      isbn.text.trim().isEmpty ? null : validarIsbn(isbn.text.trim());

  void mudarExemplares(int delta) {
    _exemplaresIniciais = (_exemplaresIniciais + delta).clamp(0, 50);
    notifyListeners();
  }

  /// Devolve o livro cadastrado, ou null se deu erro (a mensagem fica em [erro]).
  Future<Livro?> salvar() async {
    if (formKey.currentState?.validate() == false) return null;
    final anoNumero = int.tryParse(ano.text.trim());
    if (anoNumero == null) return null;
    _salvando = true;
    _erro = null;
    notifyListeners();
    try {
      final livro = await _acervo.cadastrarLivro(
        isbn: isbn.text.trim(),
        titulo: titulo.text.trim(),
        autor: autor.text.trim(),
        editora: editora.text.trim(),
        ano: anoNumero,
      );
      for (var i = 0; i < _exemplaresIniciais; i++) {
        await _acervo.adicionarExemplar(livro.isbn);
      }
      for (final c in [isbn, titulo, autor, editora, ano]) {
        c.clear();
      }
      _exemplaresIniciais = 1;
      return livro;
    } on ApiException catch (e) {
      _erro = e.mensagem;
      return null;
    } finally {
      _salvando = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    for (final c in [isbn, titulo, autor, editora, ano]) {
      c.dispose();
    }
    super.dispose();
  }
}

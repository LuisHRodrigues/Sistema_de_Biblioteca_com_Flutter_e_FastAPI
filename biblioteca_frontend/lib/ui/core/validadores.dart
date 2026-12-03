import 'formatadores.dart';

/// Validadores dos formulários (usados no `validator` dos campos do Form).
///
/// Cada um devolve a mensagem de erro, ou null quando o valor está certo.
/// As regras são as mesmas que a API confere.
abstract final class Validar {
  static String? Function(String?) obrigatorio(String campo) =>
      (valor) => (valor ?? '').trim().isEmpty ? 'Informe $campo' : null;

  static String? email(String? valor) {
    final texto = (valor ?? '').trim();
    if (texto.isEmpty) return 'Informe o e-mail';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(texto)) {
      return 'E-mail inválido';
    }
    return null;
  }

  /// Senha de login: só precisa estar preenchida.
  static String? senhaLogin(String? valor) =>
      (valor ?? '').isEmpty ? 'Informe a senha' : null;

  /// Senha nova: de 6 a 72 caracteres. Com [opcional], vazio é aceito.
  static String? Function(String?) senhaNova({bool opcional = false}) =>
      (valor) {
        final texto = valor ?? '';
        if (texto.isEmpty) return opcional ? null : 'Informe a senha';
        if (texto.length < 6) return 'Mínimo de 6 caracteres';
        if (texto.length > 72) return 'Máximo de 72 caracteres';
        return null;
      };

  static String? isbn(String? valor) {
    final texto = (valor ?? '').trim();
    if (texto.isEmpty) return 'Informe o ISBN';
    return validarIsbn(texto) ? null : 'ISBN-13 inválido';
  }

  static String? ano(String? valor) {
    final texto = (valor ?? '').trim();
    if (texto.isEmpty) return 'Informe o ano';
    final ano = int.tryParse(texto);
    if (ano == null || ano < 1 || ano > DateTime.now().year + 1) {
      return 'Ano inválido';
    }
    return null;
  }

  static String? cpf(String? valor) {
    final digitos = (valor ?? '').replaceAll(RegExp(r'\D'), '');
    if (digitos.isEmpty) return 'Informe o CPF';
    if (digitos.length != 11 || digitos == digitos[0] * 11) {
      return 'CPF inválido';
    }
    for (final tamanho in [9, 10]) {
      var soma = 0;
      for (var i = 0; i < tamanho; i++) {
        soma += int.parse(digitos[i]) * (tamanho + 1 - i);
      }
      if ((soma * 10) % 11 % 10 != int.parse(digitos[tamanho])) {
        return 'CPF inválido';
      }
    }
    return null;
  }

  static String? telefone(String? valor) {
    final digitos = (valor ?? '').replaceAll(RegExp(r'\D'), '');
    if (digitos.isEmpty) return 'Informe o telefone';
    return digitos.length < 8 ? 'Telefone inválido' : null;
  }

  static String? codigoExemplar(String? valor) =>
      (valor ?? '').trim().isEmpty ? 'Informe o código do exemplar' : null;
}

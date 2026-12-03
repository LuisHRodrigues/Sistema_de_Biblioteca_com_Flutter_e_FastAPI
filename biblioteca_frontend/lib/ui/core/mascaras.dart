import 'package:flutter/services.dart';

/// Máscaras dos campos: formatam enquanto o usuário digita.
///
/// Todas jogam fora o que não é número (regex `\D`) e limitam a quantidade de
/// dígitos, então não dá para digitar letras nem passar do tamanho.

final _naoDigito = RegExp(r'\D');

String _digitos(String texto, int maximo) {
  final d = texto.replaceAll(_naoDigito, '');
  return d.length > maximo ? d.substring(0, maximo) : d;
}

/// 52998224725 -> 529.982.247-25 (vale também para o texto pela metade).
String formatarCpf(String texto) => _digitos(texto, 11).replaceFirstMapped(
  RegExp(r'^(\d{1,3})(\d{1,3})?(\d{1,3})?(\d{1,2})?$'),
  (m) => [
    m[1],
    if (m[2] != null) '.${m[2]}',
    if (m[3] != null) '.${m[3]}',
    if (m[4] != null) '-${m[4]}',
  ].join(),
);

/// 11987654321 -> (11) 98765-4321 (celular) e 1133334444 -> (11) 3333-4444 (fixo).
String formatarTelefone(String texto) {
  final d = _digitos(texto, 11);
  if (d.length == 11) {
    return d.replaceFirstMapped(
      RegExp(r'^(\d{2})(\d{5})(\d{4})$'),
      (m) => '(${m[1]}) ${m[2]}-${m[3]}',
    );
  }
  return d.replaceFirstMapped(
    RegExp(r'^(\d{1,2})(\d{1,4})?(\d{1,4})?$'),
    (m) => [
      '(${m[1]}',
      if (m[2] != null) ') ${m[2]}',
      if (m[3] != null) '-${m[3]}',
    ].join(),
  );
}

/// Aplica uma das funções acima a cada tecla, com o cursor no fim do texto.
class Mascara extends TextInputFormatter {
  const Mascara(this._formatar);

  final String Function(String) _formatar;

  static const cpf = Mascara(formatarCpf);
  static const telefone = Mascara(formatarTelefone);

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue anterior,
    TextEditingValue novo,
  ) {
    final texto = _formatar(novo.text);
    return TextEditingValue(
      text: texto,
      selection: TextSelection.collapsed(offset: texto.length),
    );
  }
}

/// ISBN-13: só números e hífens, até 17 caracteres (13 dígitos + 4 hífens).
final mascaraIsbn = <TextInputFormatter>[
  FilteringTextInputFormatter.allow(RegExp(r'[\d-]')),
  LengthLimitingTextInputFormatter(17),
];

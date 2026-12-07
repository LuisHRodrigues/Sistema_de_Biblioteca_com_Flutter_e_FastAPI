import 'package:flutter/services.dart';

/// Máscaras que formatam o campo enquanto o usuário digita.
///
/// Aceitam só números e limitam o tamanho.

final _naoDigito = RegExp(r'\D');

String _digitos(String texto, int maximo) {
  final d = texto.replaceAll(_naoDigito, '');
  return d.length > maximo ? d.substring(0, maximo) : d;
}

/// 52998224725 -> 529.982.247-25 (funciona com o CPF incompleto).
String formatarCpf(String texto) => _digitos(texto, 11).replaceFirstMapped(
  RegExp(r'^(\d{1,3})(\d{1,3})?(\d{1,3})?(\d{1,2})?$'),
  (m) => [
    m[1],
    if (m[2] != null) '.${m[2]}',
    if (m[3] != null) '.${m[3]}',
    if (m[4] != null) '-${m[4]}',
  ].join(),
);

/// Celular: (11) 98765-4321. Fixo: (11) 3333-4444.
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

/// Aplica a formatação a cada tecla e põe o cursor no fim.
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

/// ISBN: números e hífens, até 17 caracteres.
final mascaraIsbn = <TextInputFormatter>[
  FilteringTextInputFormatter.allow(RegExp(r'[\d-]')),
  LengthLimitingTextInputFormatter(17),
];

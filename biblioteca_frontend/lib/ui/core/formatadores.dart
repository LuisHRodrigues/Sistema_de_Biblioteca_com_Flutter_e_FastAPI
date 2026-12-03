/// Formatação de datas, valores e textos no padrão brasileiro.
String _doisDigitos(int n) => n.toString().padLeft(2, '0');

/// 24/11
String dataCurta(DateTime d) =>
    '${_doisDigitos(d.day)}/${_doisDigitos(d.month)}';

/// 14/12/2026
String dataCompleta(DateTime d) =>
    '${_doisDigitos(d.day)}/${_doisDigitos(d.month)}/${d.year}';

/// R$ 6,00
String moeda(double valor) {
  final centavos = (valor * 100).round();
  final reais = (centavos ~/ 100).toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => '.',
  );
  return 'R\$ $reais,${_doisDigitos(centavos % 100)}';
}

/// plural(2, 'disponível', 'disponíveis') -> "2 disponíveis"
String plural(int n, String singular, String pluralForma) =>
    '$n ${n == 1 ? singular : pluralForma}';

/// Saudação pela hora do dia.
String saudacao(DateTime agora) {
  if (agora.hour < 12) return 'Bom dia';
  if (agora.hour < 18) return 'Boa tarde';
  return 'Boa noite';
}

/// Mesmo cálculo do dígito verificador que a API faz (ISBN-13).
bool validarIsbn(String isbn) {
  final digitos = isbn.replaceAll('-', '');
  if (!RegExp(r'^97[89]\d{10}$').hasMatch(digitos)) return false;
  var soma = 0;
  for (var i = 0; i < 12; i++) {
    soma += int.parse(digitos[i]) * (i.isEven ? 1 : 3);
  }
  return (10 - soma % 10) % 10 == int.parse(digitos[12]);
}

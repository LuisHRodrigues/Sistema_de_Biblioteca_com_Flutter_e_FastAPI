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

/// "Bom dia", "Boa tarde" ou "Boa noite".
String saudacao(DateTime agora) {
  if (agora.hour < 12) return 'Bom dia';
  if (agora.hour < 18) return 'Boa tarde';
  return 'Boa noite';
}

/// Confere o formato do ISBN-13: 13 dígitos começando com 978 ou 979.
bool validarIsbn(String isbn) =>
    RegExp(r'^97[89]\d{10}$').hasMatch(isbn.replaceAll('-', ''));

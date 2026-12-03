import 'package:material_ui/material_ui.dart';

import 'cores.dart';

/// Estilos de texto do design: Inter variável, com tamanhos medidos nas telas.
///
/// O tamanho óptico (opsz) acompanha o tamanho da fonte, como o Figma faz por padrão.
abstract final class Tipo {
  static TextStyle w(
    double tamanho,
    int peso, {
    Color cor = Cores.texto,
    double altura = 1.2,
  }) => TextStyle(
    fontFamily: 'Inter',
    fontSize: tamanho,
    fontWeight: FontWeight.values[(peso ~/ 100) - 1],
    fontVariations: [
      FontVariation('wght', peso.toDouble()),
      FontVariation('opsz', tamanho.clamp(14, 32).toDouble()),
    ],
    color: cor,
    height: altura,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static final tituloLogin = w(27, 700);
  static final tituloTela = w(22.25, 700);
  static final tituloCard = w(15, 600);
  static final meta = w(13, 400, cor: Cores.textoSecundario);
  static final chip = w(13.25, 600);
  static final navegacao = w(12, 600);
  static final corpo = w(15, 400);
  static final corpoSecundario = w(15, 400, cor: Cores.textoSecundario);
  static final label = w(12.5, 600, cor: Cores.textoSecundario);
  static final link = w(14, 600);
  static final botao = w(15, 600);
  static final legenda = w(13, 400, cor: Cores.textoSecundario);
  static final badge = w(12, 600);
}

import 'package:material_ui/material_ui.dart';

import '../theme/cores.dart';

/// Limita a largura do app em telas grandes.
///
/// O design é para celular (390 pt). Num tablet ou no navegador, sem limite,
/// os campos e cards ficariam esticados de ponta a ponta. Acima de [maxima],
/// o app fica numa coluna central, com o fundo em volta.
class LarguraMaxima extends StatelessWidget {
  const LarguraMaxima({super.key, required this.child, this.maxima = 600});

  final Widget child;
  final double maxima;

  @override
  Widget build(BuildContext context) {
    final midia = MediaQuery.of(context);
    if (midia.size.width <= maxima) return child;
    return ColoredBox(
      color: Cores.badgeFundo,
      child: Center(
        child: Container(
          width: maxima + 2, // + as duas bordas de 1 px
          decoration: const BoxDecoration(
            border: Border.symmetric(
              vertical: BorderSide(color: Cores.bordaCard),
            ),
          ),
          // As telas leem o tamanho pelo MediaQuery: passa a largura da coluna.
          child: MediaQuery(
            data: midia.copyWith(size: Size(maxima, midia.size.height)),
            child: ClipRect(child: child),
          ),
        ),
      ),
    );
  }
}

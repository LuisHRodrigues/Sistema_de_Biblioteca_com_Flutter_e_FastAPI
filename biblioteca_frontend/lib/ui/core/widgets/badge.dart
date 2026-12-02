import 'package:material_ui/material_ui.dart';

import '../theme/cores.dart';
import '../theme/tipografia.dart';

/// Etiqueta com pontinho colorido ("2 disponíveis", "Ativa", "Multa"...).
class Etiqueta extends StatelessWidget {
  const Etiqueta(
    this.texto, {
    super.key,
    required this.cor,
    this.fundo = Cores.badgeFundo,
  });

  final String texto;
  final Color cor;
  final Color fundo;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 22,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: fundo,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: cor,
              borderRadius: BorderRadius.circular(1.5),
            ),
          ),
          const SizedBox(width: 6),
          Text(texto, style: Tipo.badge),
        ],
      ),
    );
  }
}

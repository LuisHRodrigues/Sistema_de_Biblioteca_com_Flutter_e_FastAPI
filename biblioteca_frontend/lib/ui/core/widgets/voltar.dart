import 'package:material_ui/material_ui.dart';

import '../theme/cores.dart';
import 'icones.dart';

/// Seta "<" de voltar. A área de toque é maior que o desenho.
class BotaoVoltar extends StatelessWidget {
  const BotaoVoltar({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onPressed ?? () => Navigator.of(context).maybePop(),
      child: const Icone(TipoIcone.voltar, cor: Cores.texto),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../theme/cores.dart';
import '../theme/tipografia.dart';

class ChipFiltro extends StatelessWidget {
  const ChipFiltro(
    this.texto, {
    super.key,
    required this.selecionado,
    required this.onTap,
  });

  final String texto;
  final bool selecionado;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 36.33,
        padding: const EdgeInsets.symmetric(horizontal: 13.5),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selecionado ? Cores.texto : Cores.superficie,
          borderRadius: BorderRadius.circular(4),
          border: selecionado ? null : Border.all(color: Cores.bordaChip),
        ),
        child: Text(
          texto,
          style: Tipo.chip.copyWith(
            color: selecionado ? Colors.white : Cores.texto,
          ),
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../theme/cores.dart';
import '../theme/tipografia.dart';
import 'icones.dart';

/// Campo de busca com ícone de lupa.
class CampoBusca extends StatelessWidget {
  const CampoBusca({
    super.key,
    required this.controller,
    required this.dica,
    this.aoMudar,
    this.altura = 41,
  });

  final TextEditingController controller;
  final String dica;
  final ValueChanged<String>? aoMudar;
  final double altura;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: altura,
      decoration: BoxDecoration(
        color: Cores.superficie,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Cores.bordaCampo),
      ),
      padding: const EdgeInsets.only(left: 17, right: 12),
      child: Row(
        children: [
          const Icone(TipoIcone.lupa, cor: Cores.iconeInativo),
          const SizedBox(width: 14),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: aoMudar,
              style: Tipo.corpo,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration.collapsed(
                hintText: dica,
                hintStyle: Tipo.corpoSecundario,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

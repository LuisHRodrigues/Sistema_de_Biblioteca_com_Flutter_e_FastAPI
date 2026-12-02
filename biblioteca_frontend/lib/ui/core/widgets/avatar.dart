import 'package:material_ui/material_ui.dart';

import '../theme/cores.dart';
import '../theme/tipografia.dart';

/// Quadrado com as iniciais do nome ("LH").
class Avatar extends StatelessWidget {
  const Avatar(
    this.iniciais, {
    super.key,
    this.tamanho = 52.67,
    this.escuro = true,
    this.estilo,
  });

  final String iniciais;
  final double tamanho;
  final bool escuro;
  final TextStyle? estilo;

  @override
  Widget build(BuildContext context) => Container(
    width: tamanho,
    height: tamanho,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: escuro ? Cores.texto : Cores.avatarClaro,
      borderRadius: BorderRadius.circular(6),
    ),
    child: Text(
      iniciais,
      style: (estilo ?? Tipo.w(17.75, 700)).copyWith(
        color: escuro ? Colors.white : Cores.texto,
      ),
    ),
  );
}

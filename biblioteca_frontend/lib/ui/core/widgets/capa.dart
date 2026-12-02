import 'package:material_ui/material_ui.dart';

import '../theme/cores.dart';

/// Retângulo no lugar da capa do livro.
class CapaLivro extends StatelessWidget {
  const CapaLivro({
    super.key,
    required this.indice,
    this.largura = 52.7,
    this.altura = 76,
    this.raio = 4,
  });

  final int indice;
  final double largura;
  final double altura;
  final double raio;

  @override
  Widget build(BuildContext context) => Container(
    width: largura,
    height: altura,
    decoration: BoxDecoration(
      color: Cores.capa(indice),
      borderRadius: BorderRadius.circular(raio),
    ),
  );
}

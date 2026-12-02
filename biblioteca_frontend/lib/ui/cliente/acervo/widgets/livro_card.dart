import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/livro.dart';
import '../../../core/formatadores.dart';
import '../../../core/theme/cores.dart';
import '../../../core/theme/tipografia.dart';
import '../../../core/widgets/badge.dart';
import '../../../core/widgets/capa.dart';

/// Etiqueta de disponibilidade do livro ("2 disponíveis" / "Indisponível").
Etiqueta etiquetaDisponibilidade(Livro livro) => livro.disponivel
    ? Etiqueta(
        plural(livro.exemplaresDisponiveis, 'disponível', 'disponíveis'),
        cor: Cores.verde,
      )
    : const Etiqueta('Indisponível', cor: Cores.vermelho);

class LivroCard extends StatelessWidget {
  const LivroCard({
    super.key,
    required this.livro,
    required this.indice,
    required this.onTap,
  });

  final Livro livro;
  final int indice;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 110,
        padding: const EdgeInsets.symmetric(horizontal: 15.3, vertical: 15.3),
        decoration: BoxDecoration(
          color: Cores.superficie,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Cores.bordaCard),
        ),
        child: Row(
          children: [
            CapaLivro(indice: indice),
            const SizedBox(width: 15.7),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    livro.titulo,
                    style: Tipo.tituloCard,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${livro.autor} · ${livro.ano}',
                    style: Tipo.meta,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 10),
                  etiquetaDisponibilidade(livro),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

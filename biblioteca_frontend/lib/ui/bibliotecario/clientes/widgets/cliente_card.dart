import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/cliente_resumo.dart';
import '../../../core/formatadores.dart';
import '../../../core/theme/cores.dart';
import '../../../core/theme/tipografia.dart';
import '../../../core/widgets/avatar.dart';
import '../../../core/widgets/badge.dart';

/// Situação do cliente em uma linha ("1 empréstimo ativo", "R$ 6,00 pendente"...).
String resumoCliente(ClienteResumo c) {
  if (c.emprestimosAtrasados > 0) {
    return '${plural(c.emprestimosAtivos, 'empréstimo', 'empréstimos')}, '
        '${plural(c.maiorAtrasoDias, 'dia', 'dias')} de atraso';
  }
  if (c.emprestimosAtivos > 0) {
    return plural(
      c.emprestimosAtivos,
      'empréstimo ativo',
      'empréstimos ativos',
    );
  }
  if (c.multasPendentes > 0) return '${moeda(c.multasPendentesTotal)} pendente';
  if (c.reservasAtivas > 0) {
    return plural(c.reservasAtivas, 'reserva ativa', 'reservas ativas');
  }
  return 'Sem empréstimos';
}

Etiqueta etiquetaCliente(ClienteResumo c) => switch (c.situacao) {
  SituacaoCliente.multa => const Etiqueta('Multa', cor: Cores.salmao),
  SituacaoCliente.atraso => const Etiqueta('Atraso', cor: Cores.amarelo),
  SituacaoCliente.regular => const Etiqueta('Regular', cor: Cores.verde),
};

class ClienteCard extends StatelessWidget {
  const ClienteCard({
    super.key,
    required this.resumo,
    this.onTap,
    this.etiqueta,
    this.alturaMinima = 65.7,
  });

  final ClienteResumo resumo;
  final VoidCallback? onTap;

  /// Troca a etiqueta padrão (ex.: "Sem multas" na tela de empréstimo).
  final Widget? etiqueta;
  final double alturaMinima;

  @override
  Widget build(BuildContext context) {
    final c = resumo.cliente;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        constraints: BoxConstraints(minHeight: alturaMinima),
        padding: const EdgeInsets.fromLTRB(15.3, 11.7, 15.7, 11.7),
        decoration: BoxDecoration(
          color: Cores.superficie,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Cores.bordaCard),
        ),
        child: Row(
          children: [
            Avatar(
              c.iniciais,
              tamanho: 40.33,
              escuro: false,
              estilo: Tipo.w(13.5, 600),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    c.nome,
                    style: Tipo.tituloCard,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    resumoCliente(resumo),
                    style: Tipo.w(
                      13,
                      400,
                      cor: Cores.textoSecundario,
                      altura: 1.46,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            etiqueta ?? etiquetaCliente(resumo),
          ],
        ),
      ),
    );
  }
}

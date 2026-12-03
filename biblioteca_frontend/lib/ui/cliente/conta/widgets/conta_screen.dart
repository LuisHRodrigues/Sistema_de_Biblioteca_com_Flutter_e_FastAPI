import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../domain/models/emprestimo.dart';
import '../../../../domain/models/multa.dart';
import '../../../core/formatadores.dart';
import '../../../core/theme/cores.dart';
import '../../../core/theme/tipografia.dart';
import '../../../core/widgets/avatar.dart';
import '../../../core/widgets/badge.dart';
import '../../../core/widgets/botoes.dart';
import '../../../core/widgets/estado.dart';
import '../view_models/conta_view_model.dart';

Etiqueta etiquetaHistorico(Emprestimo e) {
  if (e.aberto) {
    return e.atrasado
        ? const Etiqueta('Em atraso', cor: Cores.amarelo)
        : const Etiqueta('Ativo', cor: Cores.azul);
  }
  final devolvidoComAtraso = e.dataDevolucao!.isAfter(e.dataPrevista);
  return devolvidoComAtraso
      ? const Etiqueta('Com atraso', cor: Cores.amarelo)
      : const Etiqueta('Devolvido', cor: Cores.cinza);
}

class ContaScreen extends StatefulWidget {
  const ContaScreen({super.key});

  @override
  State<ContaScreen> createState() => _ContaScreenState();
}

class _ContaScreenState extends State<ContaScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<ContaViewModel>().carregar(),
    );
  }

  void _comoRegularizar(Multa multa) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Cores.superficie,
        title: Text('Regularizar multa', style: Tipo.w(17.25, 600)),
        content: Text(
          'O pagamento de ${moeda(multa.valor)} é feito no balcão da biblioteca. '
          'Depois que o bibliotecário der baixa, você já pode fazer novos empréstimos.',
          style: Tipo.w(14, 400, altura: 1.45),
        ),
        actions: [
          BotaoTexto('Entendi', onPressed: () => Navigator.of(context).pop()),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Consumer<ContaViewModel>(
        builder: (context, vm, _) {
          final usuario = vm.usuario;
          return RefreshIndicator(
            onRefresh: vm.carregar,
            color: Cores.texto,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
              children: [
                Row(
                  children: [
                    Avatar(usuario?.iniciais ?? ''),
                    const SizedBox(width: 14.3),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 1.6),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              usuario?.nome ?? '',
                              style: Tipo.w(17.25, 600),
                            ),
                            const SizedBox(height: 2),
                            Text(usuario?.email ?? '', style: Tipo.meta),
                          ],
                        ),
                      ),
                    ),
                    BotaoTexto(
                      'Sair',
                      onPressed: vm.sair,
                      estilo: Tipo.w(14, 600),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text('Multas', style: Tipo.w(17.25, 600)),
                const SizedBox(height: 20),
                if (vm.erro != null)
                  EstadoErro(vm.erro!, aoTentarDeNovo: vm.carregar)
                else if (vm.carregando && vm.historico.isEmpty)
                  const EstadoCarregando()
                else ...[
                  if (vm.pendentes.isEmpty)
                    _CartaoSimples(
                      child: Text('Nenhuma multa pendente', style: Tipo.meta),
                    )
                  else
                    for (final (i, m) in vm.pendentes.indexed) ...[
                      if (i > 0) const SizedBox(height: 12),
                      _CardMulta(
                        multa: m,
                        aoRegularizar: () => _comoRegularizar(m),
                      ),
                    ],
                  const SizedBox(height: 19.7),
                  Text('Histórico', style: Tipo.w(17.25, 600)),
                  const SizedBox(height: 19),
                  if (vm.historico.isEmpty)
                    _CartaoSimples(
                      child: Text(
                        'Você ainda não pegou livros emprestados',
                        style: Tipo.meta,
                      ),
                    )
                  else
                    _ListaHistorico(emprestimos: vm.historico),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _CartaoSimples extends StatelessWidget {
  const _CartaoSimples({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Cores.superficie,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: Cores.bordaCard),
    ),
    child: child,
  );
}

class _CardMulta extends StatelessWidget {
  const _CardMulta({required this.multa, required this.aoRegularizar});

  final Multa multa;
  final VoidCallback aoRegularizar;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(15.3, 15.7, 15, 14.4),
      decoration: BoxDecoration(
        color: Cores.superficie,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Cores.bordaCard),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 8.7,
                          height: 8.7,
                          decoration: BoxDecoration(
                            color: Cores.salmao,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(width: 8.3),
                        Text(
                          'Multa pendente',
                          style: Tipo.w(13, 600, cor: Cores.textoSecundario),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(moeda(multa.valor), style: Tipo.w(27, 700)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(multa.titulo, style: Tipo.w(13, 400)),
                  const SizedBox(height: 3),
                  Text(
                    plural(multa.diasAtraso, 'dia de atraso', 'dias de atraso'),
                    style: Tipo.w(13, 400),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Enquanto houver multa você não pode fazer novos empréstimos',
            style: Tipo.w(13, 400, altura: 1.363),
          ),
          const SizedBox(height: 11.3),
          BotaoPrimario(
            'Regularizar multa',
            onPressed: aoRegularizar,
            altura: 46.3,
          ),
        ],
      ),
    );
  }
}

class _ListaHistorico extends StatelessWidget {
  const _ListaHistorico({required this.emprestimos});

  final List<Emprestimo> emprestimos;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Cores.superficie,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Cores.bordaCard),
      ),
      child: Column(
        children: [
          for (final (i, e) in emprestimos.indexed) ...[
            if (i > 0)
              const Divider(height: 1, thickness: 1, color: Cores.divisor),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 11.35, 16, 12.45),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(e.titulo, style: Tipo.w(15, 600, altura: 1.467)),
                        const SizedBox(height: 2),
                        Text(
                          '${dataCurta(e.dataEmprestimo)} a ${dataCurta(e.dataDevolucao ?? e.dataPrevista)}',
                          style: Tipo.meta,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  etiquetaHistorico(e),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

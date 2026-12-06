import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../domain/models/emprestimo.dart';
import '../../../core/formatadores.dart';
import '../../../core/theme/cores.dart';
import '../../../core/theme/tipografia.dart';
import '../../../core/widgets/badge.dart';
import '../../../core/widgets/botoes.dart';
import '../../../core/widgets/capa.dart';
import '../../../core/widgets/estado.dart';
import '../view_models/emprestimos_view_model.dart';

class EmprestimosScreen extends StatefulWidget {
  const EmprestimosScreen({super.key});

  @override
  State<EmprestimosScreen> createState() => _EmprestimosScreenState();
}

class _EmprestimosScreenState extends State<EmprestimosScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<EmprestimosViewModel>().carregar(),
    );
  }

  Future<void> _renovar(Emprestimo e) async {
    final mensagem = await context.read<EmprestimosViewModel>().renovar(e);
    if (mounted) avisar(context, mensagem);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Consumer<EmprestimosViewModel>(
        builder: (context, vm, _) {
          final lista = vm.abertos;
          return RefreshIndicator(
            onRefresh: vm.carregar,
            color: Cores.texto,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 22.4, 24, 24),
              children: [
                Text('Meus empréstimos', style: Tipo.tituloTela),
                const SizedBox(height: 7.3),
                Text(
                  lista.isEmpty
                      ? 'Nenhum livro com você'
                      : plural(
                          lista.length,
                          'livro com você',
                          'livros com você',
                        ),
                  style: Tipo.w(14, 400, cor: Cores.textoSecundario),
                ),
                const SizedBox(height: 18.3),
                if (vm.erro != null)
                  EstadoErro(vm.erro!, aoTentarDeNovo: vm.carregar)
                else if (vm.carregando && lista.isEmpty)
                  const EstadoCarregando()
                else if (lista.isEmpty)
                  const EstadoVazio(
                    'Quando você pegar um livro no balcão, ele aparece aqui.',
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    itemCount: lista.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 16.4),
                    itemBuilder: (_, i) => _CardEmprestimo(
                      emprestimo: lista[i],
                      indiceCapa: i,
                      maxRenovacoes: vm.regras.maxRenovacoes,
                      renovando: vm.renovando(lista[i].id),
                      aoRenovar: () => _renovar(lista[i]),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _CardEmprestimo extends StatelessWidget {
  const _CardEmprestimo({
    required this.emprestimo,
    required this.indiceCapa,
    required this.maxRenovacoes,
    required this.renovando,
    required this.aoRenovar,
  });

  final Emprestimo emprestimo;
  final int indiceCapa;
  final int maxRenovacoes;
  final bool renovando;
  final VoidCallback aoRenovar;

  @override
  Widget build(BuildContext context) {
    final e = emprestimo;
    final atrasado = e.atrasado;
    return Container(
      padding: const EdgeInsets.fromLTRB(15, 15.3, 15, 14.3),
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
              CapaLivro(
                indice: indiceCapa,
                url: emprestimo.capaUrl,
                largura: 45,
                altura: 65,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 0.4),
                    Text(
                      e.titulo,
                      style: Tipo.w(15, 600, altura: 1.467),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 2.3),
                    Text(
                      atrasado
                          ? 'Devolução prevista em ${dataCurta(e.dataPrevista)}'
                          : 'Exemplar ${e.exemplarCodigo} · retirado em ${dataCurta(e.dataEmprestimo)}',
                      style: Tipo.meta,
                    ),
                    const SizedBox(height: 7.7),
                    atrasado
                        ? Etiqueta(
                            plural(
                              e.diasAtraso,
                              'dia em atraso',
                              'dias em atraso',
                            ),
                            cor: Cores.amarelo,
                          )
                        : const Etiqueta('Em dia', cor: Cores.azul),
                  ],
                ),
              ),
            ],
          ),
          if (atrasado) ...[
            const SizedBox(height: 12.3),
            Text(
              'Empréstimos atrasados não podem ser renovados. Devolva no balcão para regularizar',
              style: Tipo.w(13, 400, cor: Cores.texto, altura: 1.468),
            ),
            const SizedBox(height: 1.7),
          ] else ...[
            const SizedBox(height: 14.4),
            Container(
              height: 62.3,
              padding: const EdgeInsets.only(left: 13, right: 13, bottom: 4),
              decoration: BoxDecoration(
                color: Cores.fundo,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _Dado(
                      rotulo: 'Devolver até',
                      valor: dataCurta(e.dataPrevista),
                    ),
                  ),
                  Expanded(
                    child: _Dado(
                      rotulo: 'Renovações',
                      valor: '${e.renovacoes} de $maxRenovacoes',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 11.7),
            BotaoPrimario(
              'Renovar empréstimo',
              onPressed: aoRenovar,
              carregando: renovando,
              altura: 46.7,
            ),
          ],
        ],
      ),
    );
  }
}

class _Dado extends StatelessWidget {
  const _Dado({required this.rotulo, required this.valor});

  final String rotulo;
  final String valor;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(rotulo, style: Tipo.w(12, 600, cor: Cores.textoSecundario)),
      const SizedBox(height: 2.7),
      Text(valor, style: Tipo.w(15.25, 700)),
    ],
  );
}

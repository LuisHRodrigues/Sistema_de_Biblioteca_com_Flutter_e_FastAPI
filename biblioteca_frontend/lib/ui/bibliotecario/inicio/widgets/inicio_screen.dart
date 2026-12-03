import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../domain/models/emprestimo.dart';
import '../../../core/formatadores.dart';
import '../../../core/theme/cores.dart';
import '../../../core/theme/tipografia.dart';
import '../../../core/widgets/badge.dart';
import '../../../core/widgets/botoes.dart';
import '../../../core/widgets/estado.dart';
import '../view_models/inicio_view_model.dart';

class InicioScreen extends StatefulWidget {
  const InicioScreen({
    super.key,
    required this.aoNovoEmprestimo,
    required this.aoRegistrarDevolucao,
    this.agora,
  });

  final VoidCallback aoNovoEmprestimo;
  final VoidCallback aoRegistrarDevolucao;

  /// Hora usada na saudação (os testes fixam um valor).
  final DateTime? agora;

  @override
  State<InicioScreen> createState() => _InicioScreenState();
}

class _InicioScreenState extends State<InicioScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<InicioViewModel>().carregar(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Consumer<InicioViewModel>(
        builder: (context, vm, _) {
          final usuario = vm.usuario;
          final painel = vm.painel;
          return RefreshIndicator(
            onRefresh: vm.carregar,
            color: Cores.texto,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 23.7, 24, 24),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Bibliotecário(a) · matrícula ${usuario?.matricula ?? ''}',
                            style: Tipo.meta,
                          ),
                          const SizedBox(height: 1),
                          Text(
                            '${saudacao(widget.agora ?? DateTime.now())}, ${usuario?.primeiroNome ?? ''}',
                            style: Tipo.tituloTela,
                          ),
                        ],
                      ),
                    ),
                    BotaoTexto(
                      'Sair',
                      onPressed: vm.sair,
                      estilo: Tipo.w(14, 600),
                    ),
                  ],
                ),
                const SizedBox(height: 22.3),
                if (vm.erro != null)
                  EstadoErro(vm.erro!, aoTentarDeNovo: vm.carregar)
                else if (painel == null)
                  const EstadoCarregando()
                else ...[
                  _LinhaNumeros(
                    esquerda: _Numero(
                      rotulo: 'Empréstimos ativos',
                      valor: painel.emprestimosAtivos,
                      cor: Cores.azul,
                    ),
                    direita: _Numero(
                      rotulo: 'Em atraso',
                      valor: painel.emAtraso,
                      cor: Cores.amarelo,
                    ),
                  ),
                  const SizedBox(height: 11.7),
                  _LinhaNumeros(
                    esquerda: _Numero(
                      rotulo: 'Reservas na fila',
                      valor: painel.reservasNaFila,
                      cor: Cores.roxo,
                    ),
                    direita: _Numero(
                      rotulo: 'Multas pendentes',
                      valor: painel.multasPendentes,
                      cor: Cores.salmao,
                    ),
                  ),
                  const SizedBox(height: 17),
                  Row(
                    children: [
                      Expanded(
                        child: BotaoPrimario(
                          'Novo empréstimo',
                          onPressed: widget.aoNovoEmprestimo,
                          altura: 51,
                        ),
                      ),
                      const SizedBox(width: 11.7),
                      Expanded(
                        child: BotaoSecundario(
                          'Registrar devolução',
                          onPressed: widget.aoRegistrarDevolucao,
                          altura: 51,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16.3),
                  Text(
                    'Devoluções previstas para hoje',
                    style: Tipo.w(17.25, 600),
                  ),
                  const SizedBox(height: 12.7),
                  if (painel.devolucoesHoje.isEmpty)
                    const EstadoVazio('Nenhuma devolução prevista para hoje')
                  else
                    _ListaDevolucoes(emprestimos: painel.devolucoesHoje),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _LinhaNumeros extends StatelessWidget {
  const _LinhaNumeros({required this.esquerda, required this.direita});

  final Widget esquerda;
  final Widget direita;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: esquerda),
        const SizedBox(width: 11.7),
        Expanded(child: direita),
      ],
    ),
  );
}

class _Numero extends StatelessWidget {
  const _Numero({required this.rotulo, required this.valor, required this.cor});

  final String rotulo;
  final int valor;
  final Color cor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 13.1, 14, 15),
      decoration: BoxDecoration(
        color: Cores.superficie,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Cores.bordaCard),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 7.7,
                height: 7.7,
                decoration: BoxDecoration(
                  color: cor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8.6),
              Expanded(
                child: Text(
                  rotulo,
                  style: Tipo.w(
                    13,
                    600,
                    cor: Cores.textoSecundario,
                    altura: 1.38,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6.6),
          Text('$valor', style: Tipo.w(25.75, 700)),
        ],
      ),
    );
  }
}

class _ListaDevolucoes extends StatelessWidget {
  const _ListaDevolucoes({required this.emprestimos});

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
            SizedBox(
              height: 63.7,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            e.titulo,
                            style: Tipo.tituloCard,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${e.clienteNome} · exemplar ${e.exemplarCodigo}',
                            style: Tipo.meta,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    if (e.temFila) ...[
                      const SizedBox(width: 12),
                      const Etiqueta('Tem fila', cor: Cores.roxo),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

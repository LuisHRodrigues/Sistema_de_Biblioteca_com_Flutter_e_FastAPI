import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../domain/models/livro.dart';
import '../../../core/formatadores.dart';
import '../../../core/theme/cores.dart';
import '../../../core/theme/tipografia.dart';
import '../../../core/widgets/badge.dart';
import '../../../core/widgets/botoes.dart';
import '../../../core/widgets/capa.dart';
import '../../../core/widgets/estado.dart';
import '../../../core/widgets/etiquetas_exemplar.dart';
import '../../../core/widgets/voltar.dart';
import '../view_models/livro_view_model.dart';

class LivroScreen extends StatefulWidget {
  const LivroScreen({super.key, required this.indiceCapa});

  final int indiceCapa;

  @override
  State<LivroScreen> createState() => _LivroScreenState();
}

class _LivroScreenState extends State<LivroScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<LivroViewModel>().carregar(),
    );
  }

  Future<void> _reservar() async {
    final mensagem = await context.read<LivroViewModel>().reservar();
    if (mounted) avisar(context, mensagem);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Consumer<LivroViewModel>(
          builder: (context, vm, _) {
            final livro = vm.livro;
            return ListView(
              padding: const EdgeInsets.fromLTRB(24, 30.67, 24, 24),
              children: [
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: EdgeInsets.only(left: 7.33),
                    child: BotaoVoltar(),
                  ),
                ),
                const SizedBox(height: 35),
                _Cabecalho(livro: livro, indiceCapa: widget.indiceCapa),
                const SizedBox(height: 20),
                _CardInformacoes(livro: livro),
                const SizedBox(height: 20.3),
                Text('Exemplares', style: Tipo.w(17.25, 600)),
                const SizedBox(height: 10),
                if (vm.erro != null)
                  EstadoErro(vm.erro!, aoTentarDeNovo: vm.carregar)
                else if (vm.carregando && vm.exemplares.isEmpty)
                  const EstadoCarregando()
                else
                  for (final (i, ex) in vm.exemplares.indexed) ...[
                    if (i > 0) const SizedBox(height: 8),
                    Container(
                      height: 47,
                      padding: const EdgeInsets.only(left: 16, right: 15.7),
                      decoration: BoxDecoration(
                        color: Cores.superficie,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: Cores.bordaCard),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Exemplar ${ex.codigo}',
                              style: Tipo.w(14, 400),
                            ),
                          ),
                          etiquetaExemplar(ex.status),
                        ],
                      ),
                    ),
                  ],
                const SizedBox(height: 19),
                BotaoPrimario(
                  'Reservar livro',
                  onPressed: _reservar,
                  carregando: vm.reservando,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Cabecalho extends StatelessWidget {
  const _Cabecalho({required this.livro, required this.indiceCapa});

  final Livro livro;
  final int indiceCapa;

  @override
  Widget build(BuildContext context) {
    final total = livro.totalExemplares;
    final disp = livro.exemplaresDisponiveis;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CapaLivro(
          indice: indiceCapa,
          url: livro.capaUrl,
          largura: 95.33,
          altura: 140,
          raio: 6,
        ),
        const SizedBox(width: 20.7),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 0),
              Text(livro.titulo, style: Tipo.tituloTela),
              const SizedBox(height: 8.6),
              Text(
                livro.autor,
                style: Tipo.w(15, 400, cor: Cores.textoSecundario),
              ),
              const SizedBox(height: 11.7),
              Etiqueta(
                total == 0
                    ? 'Sem exemplares'
                    : '$disp de ${plural(total, 'disponível', 'disponíveis')}',
                cor: disp > 0 ? Cores.verde : Cores.salmao,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CardInformacoes extends StatelessWidget {
  const _CardInformacoes({required this.livro});

  final Livro livro;

  @override
  Widget build(BuildContext context) {
    Widget campo(String rotulo, String valor) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(rotulo, style: Tipo.label),
        const SizedBox(height: 3.3),
        Text(valor, style: Tipo.w(14, 400)),
      ],
    );
    final fila = livro.reservasNaFila;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18.4),
      decoration: BoxDecoration(
        color: Cores.superficie,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Cores.bordaCard),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: campo('ISBN', livro.isbnFormatado)),
              const SizedBox(width: 12),
              Expanded(child: campo('Ano', '${livro.ano}')),
            ],
          ),
          const SizedBox(height: 14.7),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: campo('Editora', livro.editora)),
              const SizedBox(width: 12),
              Expanded(
                child: campo(
                  'Fila de reserva',
                  fila == 0 ? 'Ninguém' : plural(fila, 'pessoa', 'pessoas'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

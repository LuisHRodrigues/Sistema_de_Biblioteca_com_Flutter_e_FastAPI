import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../domain/models/exemplar.dart';
import '../../../core/formatadores.dart';
import '../../../core/theme/cores.dart';
import '../../../core/theme/tipografia.dart';
import '../../../core/widgets/badge.dart';
import '../../../core/widgets/botoes.dart';
import '../../../core/widgets/campo.dart';
import '../../../core/widgets/capa.dart';
import '../../../core/widgets/estado.dart';
import '../../../core/widgets/icones.dart';
import '../../../core/widgets/voltar.dart';
import '../view_models/exemplares_view_model.dart';

String _detalhe(Exemplar e) => switch (e.status) {
  StatusExemplar.emprestado =>
    e.emprestimoAtual == null
        ? 'Emprestado'
        : 'Com ${e.emprestimoAtual!.clienteNome} até ${dataCurta(e.emprestimoAtual!.dataPrevista)}',
  StatusExemplar.disponivel => e.localizacao ?? 'Sem localização',
  StatusExemplar.indisponivel => 'Fora de circulação',
};

Etiqueta _etiqueta(StatusExemplar s) => switch (s) {
  StatusExemplar.disponivel => const Etiqueta('Disponível', cor: Cores.verde),
  StatusExemplar.emprestado => const Etiqueta('Emprestado', cor: Cores.azul),
  StatusExemplar.indisponivel => const Etiqueta(
    'Indisponível',
    cor: Cores.vermelho,
  ),
};

class ExemplaresScreen extends StatefulWidget {
  const ExemplaresScreen({super.key, required this.indiceCapa});

  final int indiceCapa;

  @override
  State<ExemplaresScreen> createState() => _ExemplaresScreenState();
}

class _ExemplaresScreenState extends State<ExemplaresScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<ExemplaresViewModel>().carregar(),
    );
  }

  Future<void> _resultado(Future<String?> acao, String sucesso) async {
    final erro = await acao;
    if (mounted) avisar(context, erro ?? sucesso);
  }

  Future<void> _adicionar() async {
    final vm = context.read<ExemplaresViewModel>();
    final codigo = TextEditingController();
    final local = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => _Dialogo(
        titulo: 'Adicionar exemplar',
        campos: [
          CampoComLabel(
            label: 'Código (opcional)',
            campo: CampoTexto(
              controller: codigo,
              dica: 'Ex.: AB-1234',
              maiusculas: true,
              altura: 47.3,
            ),
          ),
          const SizedBox(height: 12),
          CampoComLabel(
            label: 'Localização',
            campo: CampoTexto(
              controller: local,
              dica: 'Ex.: Estante B3',
              altura: 47.3,
            ),
          ),
        ],
      ),
    );
    if (ok == true) {
      await _resultado(
        vm.adicionar(
          codigo: codigo.text.trim().toUpperCase(),
          localizacao: local.text.trim(),
        ),
        'Exemplar adicionado',
      );
    }
  }

  Future<void> _editarLocal(Exemplar e) async {
    final vm = context.read<ExemplaresViewModel>();
    final local = TextEditingController(text: e.localizacao);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => _Dialogo(
        titulo: 'Localização do exemplar ${e.codigo}',
        campos: [
          CampoTexto(controller: local, dica: 'Ex.: Estante B3', altura: 47.3),
        ],
      ),
    );
    if (ok == true) {
      await _resultado(
        vm.mudarLocalizacao(e, local.text.trim()),
        'Localização salva',
      );
    }
  }

  void _menu(Exemplar e, Offset posicao) async {
    final vm = context.read<ExemplaresViewModel>();
    final emprestado = e.status == StatusExemplar.emprestado;
    final escolha = await showMenu<String>(
      context: context,
      color: Cores.superficie,
      position: RelativeRect.fromLTRB(
        posicao.dx - 200,
        posicao.dy,
        posicao.dx,
        posicao.dy,
      ),
      items: [
        if (e.status == StatusExemplar.indisponivel)
          PopupMenuItem(
            value: 'disponivel',
            child: Text('Marcar como disponível', style: Tipo.w(14, 500)),
          ),
        if (e.status == StatusExemplar.disponivel)
          PopupMenuItem(
            value: 'indisponivel',
            child: Text('Tirar de circulação', style: Tipo.w(14, 500)),
          ),
        PopupMenuItem(
          value: 'local',
          child: Text('Editar localização', style: Tipo.w(14, 500)),
        ),
        if (!emprestado)
          PopupMenuItem(
            value: 'remover',
            child: Text(
              'Remover exemplar',
              style: Tipo.w(14, 500, cor: Cores.vermelhoTexto),
            ),
          ),
      ],
    );
    switch (escolha) {
      case 'disponivel':
        await _resultado(
          vm.mudarStatus(e, StatusExemplar.disponivel),
          'Exemplar disponível',
        );
      case 'indisponivel':
        await _resultado(
          vm.mudarStatus(e, StatusExemplar.indisponivel),
          'Exemplar fora de circulação',
        );
      case 'local':
        await _editarLocal(e);
      case 'remover':
        await _resultado(vm.remover(e), 'Exemplar removido');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Consumer<ExemplaresViewModel>(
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
                const SizedBox(height: 30.7),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CapaLivro(
                      indice: widget.indiceCapa,
                      url: livro.capaUrl,
                      largura: 56.7,
                      altura: 80,
                      raio: 4,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(livro.titulo, style: Tipo.tituloTela),
                          const SizedBox(height: 3.4),
                          Text(
                            '${livro.autor} · ${livro.ano}',
                            style: Tipo.meta,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${plural(vm.exemplares.length, 'exemplar', 'exemplares')} · '
                            '${plural(vm.disponiveis, 'disponível', 'disponíveis')}',
                            style: Tipo.meta,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15.3),
                if (vm.erro != null)
                  EstadoErro(vm.erro!, aoTentarDeNovo: vm.carregar)
                else if (vm.carregando && vm.exemplares.isEmpty)
                  const EstadoCarregando()
                else if (vm.exemplares.isEmpty)
                  const EstadoVazio('Este livro ainda não tem exemplares')
                else
                  Container(
                    decoration: BoxDecoration(
                      color: Cores.superficie,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Cores.bordaCard),
                    ),
                    child: ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: EdgeInsets.zero,
                      itemCount: vm.exemplares.length,
                      separatorBuilder: (_, _) => const Divider(
                        height: 1,
                        thickness: 1,
                        color: Cores.divisor,
                      ),
                      itemBuilder: (_, i) {
                        final e = vm.exemplares[i];
                        return _Linha(exemplar: e, aoMenu: (p) => _menu(e, p));
                      },
                    ),
                  ),
                const SizedBox(height: 15.3),
                BotaoSecundario(
                  'Adicionar exemplar',
                  onPressed: _adicionar,
                  altura: 49,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Linha extends StatelessWidget {
  const _Linha({required this.exemplar, required this.aoMenu});

  final Exemplar exemplar;
  final ValueChanged<Offset> aoMenu;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14.65, 16, 15.25),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Exemplar ${exemplar.codigo}', style: Tipo.tituloCard),
                const SizedBox(height: 0.9),
                Text(
                  _detalhe(exemplar),
                  style: Tipo.w(
                    13,
                    400,
                    cor: Cores.textoSecundario,
                    altura: 1.385,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          _etiqueta(exemplar.status),
          const SizedBox(width: 20.7),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (d) => aoMenu(d.globalPosition),
            child: const SizedBox(
              width: 24,
              height: 36,
              child: Center(child: Icone(TipoIcone.pontos, cor: Cores.texto)),
            ),
          ),
        ],
      ),
    );
  }
}

class _Dialogo extends StatelessWidget {
  const _Dialogo({required this.titulo, required this.campos});

  final String titulo;
  final List<Widget> campos;

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: Cores.fundo,
    title: Text(titulo, style: Tipo.w(17.25, 600)),
    content: Column(mainAxisSize: MainAxisSize.min, children: campos),
    actions: [
      BotaoTexto('Cancelar', onPressed: () => Navigator.of(context).pop(false)),
      const SizedBox(width: 16),
      BotaoTexto('Salvar', onPressed: () => Navigator.of(context).pop(true)),
    ],
  );
}

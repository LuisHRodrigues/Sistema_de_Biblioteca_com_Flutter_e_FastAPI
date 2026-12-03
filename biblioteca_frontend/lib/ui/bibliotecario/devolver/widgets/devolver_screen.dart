import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../domain/models/devolucao.dart';
import '../../../../domain/models/emprestimo.dart';
import '../../../core/formatadores.dart';
import '../../../core/theme/cores.dart';
import '../../../core/theme/tipografia.dart';
import '../../../core/widgets/badge.dart';
import '../../../core/widgets/botoes.dart';
import '../../../core/widgets/campo.dart';
import '../../../core/widgets/cartao.dart';
import '../../../core/widgets/estado.dart';
import '../../../core/validadores.dart';
import '../view_models/devolver_view_model.dart';

class DevolverScreen extends StatefulWidget {
  const DevolverScreen({super.key});

  @override
  State<DevolverScreen> createState() => _DevolverScreenState();
}

class _DevolverScreenState extends State<DevolverScreen> {
  final _rolagem = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<DevolverViewModel>().carregar(),
    );
  }

  @override
  void dispose() {
    _rolagem.dispose();
    super.dispose();
  }

  /// Sobe até o topo para mostrar o resultado da devolução.
  void _mostrarResultado() {
    if (mounted && _rolagem.hasClients) {
      _rolagem.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> _confirmarCodigo() async {
    FocusScope.of(context).unfocus();
    await context.read<DevolverViewModel>().registrar();
    _mostrarResultado();
  }

  /// Pop-up de confirmação ao tocar num empréstimo da lista.
  Future<void> _confirmarEmprestimo(Emprestimo e) async {
    final vm = context.read<DevolverViewModel>();
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Cores.superficie,
        title: Text('Confirmar devolução?', style: Tipo.w(17.25, 600)),
        content: Text.rich(
          TextSpan(
            children: [
              const TextSpan(text: 'Registrar a devolução de '),
              TextSpan(text: e.titulo, style: Tipo.w(14, 600, altura: 1.45)),
              TextSpan(
                text:
                    ' (exemplar ${e.exemplarCodigo}), emprestado para '
                    '${e.clienteNome}.',
              ),
              if (e.atrasado)
                TextSpan(
                  text:
                      '\n\nEstá ${plural(e.diasAtraso, 'dia', 'dias')} '
                      'atrasado: a multa será gerada.',
                  style: Tipo.w(
                    14,
                    500,
                    cor: Cores.vermelhoTexto,
                    altura: 1.45,
                  ),
                ),
            ],
          ),
          style: Tipo.w(14, 400, altura: 1.45),
        ),
        actions: [
          BotaoTexto(
            'Cancelar',
            onPressed: () => Navigator.of(context).pop(false),
          ),
          BotaoTexto(
            'Confirmar',
            onPressed: () => Navigator.of(context).pop(true),
            estilo: Tipo.botao,
          ),
        ],
      ),
    );
    if (confirmar != true) return;
    await vm.devolverEmprestimo(e);
    _mostrarResultado();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Consumer<DevolverViewModel>(
        builder: (context, vm, _) => Form(
          key: vm.formKey,
          child: RefreshIndicator(
            onRefresh: vm.carregar,
            color: Cores.texto,
            child: ListView(
              controller: _rolagem,
              padding: const EdgeInsets.fromLTRB(24, 22.4, 24, 24),
              children: [
                Text('Registrar devolução', style: Tipo.tituloTela),
                const SizedBox(height: 17.4),
                Text('Código do exemplar', style: Tipo.label),
                const SizedBox(height: 8.3),
                CampoTexto(
                  controller: vm.codigo,
                  validador: Validar.codigoExemplar,
                  dica: 'Ex.: AB-1234',
                  altura: 52,
                  maiusculas: true,
                  acao: TextInputAction.done,
                  aoEnviar: (_) => _confirmarCodigo(),
                ),
                const SizedBox(height: 12),
                BotaoPrimario(
                  'Confirmar devolução',
                  onPressed: vm.registrando ? null : _confirmarCodigo,
                  carregando: vm.registrando,
                ),
                if (vm.erro != null) ...[
                  const SizedBox(height: 14.7),
                  EstadoErro(vm.erro!),
                ] else if (vm.resultado != null) ...[
                  const SizedBox(height: 14.7),
                  _Resultado(devolucao: vm.resultado!),
                ],
                const SizedBox(height: 26),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Expanded(
                      child: Text(
                        'Empréstimos ativos',
                        style: Tipo.w(17.25, 600),
                      ),
                    ),
                    if (vm.ativos.isNotEmpty)
                      Text('${vm.ativos.length}', style: Tipo.meta),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Toque em um empréstimo para registrar a devolução',
                  style: Tipo.meta,
                ),
                const SizedBox(height: 14),
                if (vm.erroLista != null)
                  EstadoErro(vm.erroLista!, aoTentarDeNovo: vm.carregar)
                else if (vm.carregando && vm.ativos.isEmpty)
                  const EstadoCarregando()
                else if (vm.ativos.isEmpty)
                  const EstadoVazio('Nenhum livro emprestado no momento')
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    itemCount: vm.ativos.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, i) {
                      final e = vm.ativos[i];
                      return _CardEmprestimoAtivo(
                        emprestimo: e,
                        onTap: vm.registrando
                            ? null
                            : () => _confirmarEmprestimo(e),
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Livro emprestado: título, código do exemplar, cliente e se está no prazo.
class _CardEmprestimoAtivo extends StatelessWidget {
  const _CardEmprestimoAtivo({required this.emprestimo, this.onTap});

  final Emprestimo emprestimo;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final e = emprestimo;
    return Cartao(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  e.titulo,
                  style: Tipo.tituloCard,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text('Exemplar ${e.exemplarCodigo}', style: Tipo.meta),
                const SizedBox(height: 2),
                Text(
                  e.clienteNome,
                  style: Tipo.meta,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  e.atrasado
                      ? 'Venceu em ${dataCompleta(e.dataPrevista)}'
                      : 'Devolver até ${dataCompleta(e.dataPrevista)}',
                  style: Tipo.meta,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          e.atrasado
              ? Etiqueta(
                  'Atrasado · ${plural(e.diasAtraso, 'dia', 'dias')}',
                  cor: Cores.vermelho,
                )
              : const Etiqueta('No prazo', cor: Cores.verde),
        ],
      ),
    );
  }
}

class _Resultado extends StatelessWidget {
  const _Resultado({required this.devolucao});

  final Devolucao devolucao;

  @override
  Widget build(BuildContext context) {
    final e = devolucao.emprestimo;
    final multa = devolucao.multa;
    final reserva = devolucao.reservaNotificada;
    Widget linha(String rotulo, String valor) => Row(
      children: [
        Expanded(
          child: Text(
            rotulo,
            style: Tipo.w(14, 400, cor: Cores.textoSecundario),
          ),
        ),
        Text(valor, style: Tipo.w(14, 600)),
      ],
    );
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16.3, 16, 15.6),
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
                    Text('Devolução registrada', style: Tipo.w(17, 700)),
                    const SizedBox(height: 2.7),
                    Text(
                      '${e.titulo} · exemplar ${e.exemplarCodigo} · ${e.clienteNome}',
                      style: Tipo.w(
                        13,
                        400,
                        cor: Cores.textoSecundario,
                        altura: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              const Etiqueta('Disponível', cor: Cores.verde),
            ],
          ),
          const SizedBox(height: 14.7),
          linha('Devolver até', dataCompleta(e.dataPrevista)),
          const SizedBox(height: 14),
          linha(
            'Devolvido em',
            dataCompleta(e.dataDevolucao ?? DateTime.now()),
          ),
          if (multa != null) ...[
            const SizedBox(height: 14.7),
            _Caixa(
              cor: Cores.salmao,
              alturaMinima: 59.4,
              topo: 6.9,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Multa gerada',
                          style: Tipo.w(14, 600, altura: 1.5),
                        ),
                        Text(
                          '${plural(multa.diasAtraso, 'dia', 'dias')} × '
                          '${moeda(multa.diasAtraso == 0 ? multa.valor : multa.valor / multa.diasAtraso)}',
                          style: Tipo.w(14, 400, altura: 1.5),
                        ),
                      ],
                    ),
                  ),
                  Text(moeda(multa.valor), style: Tipo.w(17.25, 700)),
                ],
              ),
            ),
          ],
          if (reserva != null) ...[
            const SizedBox(height: 12.3),
            _Caixa(
              cor: Cores.roxo,
              alturaMinima: 58.4,
              topo: 9.9,
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: 'Há reserva para este livro. ',
                      style: Tipo.w(14, 600, altura: 1.38),
                    ),
                    TextSpan(
                      text: '${reserva.clienteNome}, 1ª da fila, foi avisada',
                      style: Tipo.w(14, 400, altura: 1.38),
                    ),
                  ],
                ),
                style: Tipo.w(14, 400, altura: 1.38),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Caixa cinza com o quadradinho colorido à esquerda (multa, reserva).
class _Caixa extends StatelessWidget {
  const _Caixa({
    required this.cor,
    required this.child,
    required this.alturaMinima,
    this.topo = 8.9,
  });

  final Color cor;
  final Widget child;
  final double alturaMinima;
  final double topo;

  @override
  Widget build(BuildContext context) => Container(
    constraints: BoxConstraints(minHeight: alturaMinima),
    padding: EdgeInsets.fromLTRB(13.7, topo, 14, 8.9),
    decoration: BoxDecoration(
      color: Cores.fundo,
      borderRadius: BorderRadius.circular(6),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 3),
          child: Container(
            width: 8.3,
            height: 8.3,
            decoration: BoxDecoration(
              color: cor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        const SizedBox(width: 10.7),
        Expanded(child: child),
      ],
    ),
  );
}

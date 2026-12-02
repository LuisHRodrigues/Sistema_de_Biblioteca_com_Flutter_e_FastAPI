import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../domain/models/devolucao.dart';
import '../../../core/formatadores.dart';
import '../../../core/theme/cores.dart';
import '../../../core/theme/tipografia.dart';
import '../../../core/widgets/badge.dart';
import '../../../core/widgets/borda_tracejada.dart';
import '../../../core/widgets/campo.dart';
import '../../../core/widgets/estado.dart';
import '../../../core/widgets/icones.dart';
import '../../../core/validadores.dart';
import '../view_models/devolver_view_model.dart';

class DevolverScreen extends StatelessWidget {
  const DevolverScreen({super.key, required this.lerComCamera});

  /// Abre a câmera e devolve o código lido (ou null).
  final Future<String?> Function(BuildContext context) lerComCamera;

  Future<void> _ler(BuildContext context) async {
    final viewModel = context.read<DevolverViewModel>();
    final codigo = await lerComCamera(context);
    if (codigo != null) await viewModel.registrar(codigo);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Consumer<DevolverViewModel>(
        builder: (context, vm, _) => Form(
          key: vm.formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 22.4, 24, 24),
            children: [
              Text('Registrar devolução', style: Tipo.tituloTela),
              const SizedBox(height: 17.4),
              GestureDetector(
                onTap: () => _ler(context),
                child: CaixaTracejada(
                  cor: Cores.bordaCampo,
                  child: Container(
                    height: 136,
                    color: Cores.superficie,
                    child: Column(
                      children: [
                        const SizedBox(height: 39),
                        const Icone(TipoIcone.scanner, cor: Cores.iconeInativo),
                        const SizedBox(height: 15),
                        Text(
                          'Aponte a câmera para o código do exemplar',
                          style: Tipo.w(14, 400, cor: Cores.textoSecundario),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14.3),
              Text('Ou digite o código', style: Tipo.label),
              const SizedBox(height: 8.3),
              CampoTexto(
                controller: vm.codigo,
                validador: Validar.codigoExemplar,
                altura: 52,
                maiusculas: true,
                acao: TextInputAction.done,
                aoEnviar: (_) => vm.registrar(),
              ),
              const SizedBox(height: 14.7),
              if (vm.registrando)
                const EstadoCarregando()
              else if (vm.erro != null)
                EstadoErro(vm.erro!)
              else if (vm.resultado != null)
                _Resultado(devolucao: vm.resultado!),
            ],
          ),
        ),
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

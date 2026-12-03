import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../domain/models/cliente_resumo.dart';
import '../../../core/formatadores.dart';
import '../../../core/theme/cores.dart';
import '../../../core/theme/tipografia.dart';
import '../../../core/widgets/badge.dart';
import '../../../core/widgets/botoes.dart';
import '../../../core/widgets/campo.dart';
import '../../../core/widgets/estado.dart';
import '../../../core/widgets/etiquetas_exemplar.dart';
import '../../clientes/widgets/cliente_card.dart';
import '../view_models/emprestar_view_model.dart';

class EmprestarScreen extends StatefulWidget {
  const EmprestarScreen({super.key, required this.escolherCliente});

  /// Abre a lista de clientes e devolve o escolhido.
  final Future<ClienteResumo?> Function(BuildContext context) escolherCliente;

  @override
  State<EmprestarScreen> createState() => _EmprestarScreenState();
}

class _EmprestarScreenState extends State<EmprestarScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<EmprestarViewModel>().iniciar(),
    );
  }

  Future<void> _escolher() async {
    final vm = context.read<EmprestarViewModel>();
    final c = await widget.escolherCliente(context);
    if (c != null) vm.escolherCliente(c);
  }

  Future<void> _confirmar() async {
    final mensagem = await context.read<EmprestarViewModel>().confirmar();
    if (mounted) avisar(context, mensagem);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Consumer<EmprestarViewModel>(
        builder: (context, vm, _) {
          final cliente = vm.cliente;
          final exemplar = vm.exemplar;
          return ListView(
            padding: const EdgeInsets.fromLTRB(24, 22.4, 24, 24),
            children: [
              Text('Realizar empréstimo', style: Tipo.tituloTela),
              const SizedBox(height: 17.7),
              Text('1. Cliente', style: Tipo.label),
              const SizedBox(height: 9.7),
              if (cliente == null)
                _CartaoEscolher(onTap: _escolher)
              else
                ClienteCard(
                  resumo: cliente,
                  onTap: _escolher,
                  alturaMinima: 69.3,
                  etiqueta: cliente.multasPendentes > 0
                      ? const Etiqueta('Multa pendente', cor: Cores.salmao)
                      : const Etiqueta('Sem multas', cor: Cores.verde),
                ),
              const SizedBox(height: 16),
              Text('2. Código do exemplar', style: Tipo.label),
              const SizedBox(height: 8.3),
              CampoTexto(
                controller: vm.codigo,
                altura: 51,
                maiusculas: true,
                acao: TextInputAction.search,
                aoMudar: vm.aoDigitarCodigo,
                aoEnviar: (_) => vm.buscarExemplar(),
              ),
              const SizedBox(height: 7.4),
              if (vm.buscando)
                const EstadoCarregando()
              else if (vm.erroExemplar != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    vm.erroExemplar!,
                    style: Tipo.w(13, 500, cor: Cores.vermelhoTexto),
                  ),
                )
              else if (exemplar != null)
                Container(
                  height: 66.3,
                  padding: const EdgeInsets.only(
                    left: 16,
                    right: 16,
                    bottom: 1.3,
                  ),
                  decoration: BoxDecoration(
                    color: Cores.superficie,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Cores.bordaCard),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(exemplar.titulo ?? '', style: Tipo.tituloCard),
                            const SizedBox(height: 2.7),
                            Text(exemplar.autor ?? '', style: Tipo.meta),
                          ],
                        ),
                      ),
                      etiquetaExemplar(exemplar.status),
                    ],
                  ),
                ),
              const SizedBox(height: 15.3),
              Container(
                height: 44.3,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Cores.badgeFundo,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Data prevista de devolução',
                        style: Tipo.w(14, 400, cor: Cores.textoSecundario),
                      ),
                    ),
                    Text(dataCompleta(vm.dataPrevista), style: Tipo.w(14, 600)),
                  ],
                ),
              ),
              const SizedBox(height: 15.3),
              BotaoPrimario(
                'Confirmar empréstimo',
                onPressed: vm.podeConfirmar ? _confirmar : null,
                carregando: vm.confirmando,
                altura: 49,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CartaoEscolher extends StatelessWidget {
  const _CartaoEscolher({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      height: 69.3,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        color: Cores.superficie,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Cores.bordaCard),
      ),
      child: Text(
        'Toque para escolher o cliente',
        style: Tipo.w(15, 400, cor: Cores.textoSecundario),
      ),
    ),
  );
}

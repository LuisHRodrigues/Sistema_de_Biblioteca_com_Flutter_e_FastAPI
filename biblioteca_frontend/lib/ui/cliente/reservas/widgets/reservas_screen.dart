import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/reserva.dart';
import '../../../core/formatadores.dart';
import '../../../core/theme/cores.dart';
import '../../../core/theme/tipografia.dart';
import '../../../core/widgets/badge.dart';
import '../../../core/widgets/botoes.dart';
import '../../../core/widgets/capa.dart';
import '../../../core/widgets/estado.dart';
import '../view_models/reservas_view_model.dart';

Etiqueta etiquetaReserva(StatusReserva status) => switch (status) {
  StatusReserva.ativa => const Etiqueta('Ativa', cor: Cores.roxo),
  StatusReserva.notificada => const Etiqueta(
    'Pronta para retirada',
    cor: Cores.verde,
  ),
  StatusReserva.atendida => const Etiqueta('Atendida', cor: Cores.cinza),
  StatusReserva.cancelada => const Etiqueta('Cancelada', cor: Cores.cinza),
};

class ReservasScreen extends StatefulWidget {
  const ReservasScreen({super.key, required this.viewModel});

  final ReservasViewModel viewModel;

  @override
  State<ReservasScreen> createState() => _ReservasScreenState();
}

class _ReservasScreenState extends State<ReservasScreen> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.carregar();
  }

  Future<void> _cancelar(Reserva r) async {
    final erro = await widget.viewModel.cancelar(r);
    if (mounted) avisar(context, erro ?? 'Reserva de ${r.titulo} cancelada');
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;
    return SafeArea(
      bottom: false,
      child: ListenableBuilder(
        listenable: vm,
        builder: (context, _) {
          final abertas = vm.emAberto;
          final anteriores = vm.anteriores;
          return RefreshIndicator(
            onRefresh: vm.carregar,
            color: Cores.texto,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 22.4, 24, 24),
              children: [
                Text('Minhas reservas', style: Tipo.tituloTela),
                const SizedBox(height: 7.3),
                Text(
                  'Você será avisado quando chegar a sua vez na fila',
                  style: Tipo.w(14, 400, cor: Cores.textoSecundario),
                ),
                const SizedBox(height: 18.3),
                if (vm.erro != null)
                  EstadoErro(vm.erro!, aoTentarDeNovo: vm.carregar)
                else if (vm.carregando && abertas.isEmpty && anteriores.isEmpty)
                  const EstadoCarregando()
                else if (abertas.isEmpty && anteriores.isEmpty)
                  const EstadoVazio(
                    'Você não tem reservas. Reserve um livro indisponível pelo Acervo.',
                  )
                else ...[
                  for (final (i, r) in abertas.indexed) ...[
                    if (i > 0) const SizedBox(height: 15.3),
                    _CardReserva(
                      reserva: r,
                      indiceCapa: i,
                      cancelando: vm.cancelando(r.id),
                      aoCancelar: () => _cancelar(r),
                    ),
                  ],
                  if (anteriores.isNotEmpty) ...[
                    const SizedBox(height: 22.7),
                    Text('Anteriores', style: Tipo.w(17.25, 600)),
                    const SizedBox(height: 19.3),
                    for (final (i, r) in anteriores.indexed) ...[
                      if (i > 0) const SizedBox(height: 8),
                      _LinhaAnterior(reserva: r),
                    ],
                  ],
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _CardReserva extends StatelessWidget {
  const _CardReserva({
    required this.reserva,
    required this.indiceCapa,
    required this.cancelando,
    required this.aoCancelar,
  });

  final Reserva reserva;
  final int indiceCapa;
  final bool cancelando;
  final VoidCallback aoCancelar;

  @override
  Widget build(BuildContext context) {
    final notificada = reserva.status == StatusReserva.notificada;
    return Container(
      padding: const EdgeInsets.fromLTRB(15, 15.3, 15, 14.1),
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
              CapaLivro(indice: indiceCapa + 1, largura: 45, altura: 65),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 0.4),
                    Text(reserva.titulo, style: Tipo.w(15, 600, altura: 1.467)),
                    const SizedBox(height: 2.3),
                    Text(
                      'Reservado em ${dataCurta(reserva.dataReserva)}',
                      style: Tipo.meta,
                    ),
                    const SizedBox(height: 7.7),
                    etiquetaReserva(reserva.status),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Container(
                width: 64.7,
                height: 67.3,
                decoration: BoxDecoration(
                  color: Cores.fundo,
                  borderRadius: BorderRadius.circular(6),
                ),
                padding: const EdgeInsets.only(top: 3.4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      notificada ? 'Sua' : '${reserva.posicao ?? '-'}º',
                      style: Tipo.w(22, 700),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      notificada ? 'vez' : 'na fila',
                      style: Tipo.w(11, 600, cor: Cores.textoSecundario),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14.4),
          BotaoSecundario(
            'Cancelar reserva',
            onPressed: aoCancelar,
            carregando: cancelando,
            altura: 45.3,
          ),
        ],
      ),
    );
  }
}

class _LinhaAnterior extends StatelessWidget {
  const _LinhaAnterior({required this.reserva});

  final Reserva reserva;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 71.3,
      padding: const EdgeInsets.symmetric(horizontal: 16),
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
                Text(
                  reserva.titulo,
                  style: Tipo.tituloCard,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  'Reservado em ${dataCurta(reserva.dataReserva)}',
                  style: Tipo.meta,
                ),
              ],
            ),
          ),
          etiquetaReserva(reserva.status),
        ],
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/cliente_resumo.dart';
import '../../../core/theme/cores.dart';
import '../../../core/theme/tipografia.dart';
import '../../../core/widgets/campo_busca.dart';
import '../../../core/widgets/estado.dart';
import '../../../core/widgets/voltar.dart';
import '../view_models/clientes_view_model.dart';
import 'cliente_card.dart';

class ClientesScreen extends StatefulWidget {
  const ClientesScreen({
    super.key,
    required this.viewModel,
    required this.aoAbrirCliente,
    this.aoNovoCliente,
    this.modoSelecao = false,
  });

  final ClientesViewModel viewModel;

  /// Tocar num cliente: edita (aba Clientes) ou escolhe (tela de empréstimo).
  final ValueChanged<ClienteResumo> aoAbrirCliente;
  final VoidCallback? aoNovoCliente;
  final bool modoSelecao;

  @override
  State<ClientesScreen> createState() => _ClientesScreenState();
}

class _ClientesScreenState extends State<ClientesScreen> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.carregar();
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;
    final conteudo = SafeArea(
      bottom: false,
      child: ListenableBuilder(
        listenable: vm,
        builder: (context, _) => RefreshIndicator(
          onRefresh: vm.carregar,
          color: Cores.texto,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
            children: [
              SizedBox(
                height: 40,
                child: Row(
                  children: [
                    if (widget.modoSelecao) ...[
                      const BotaoVoltar(),
                      const SizedBox(width: 12),
                    ],
                    Text(
                      widget.modoSelecao ? 'Escolher cliente' : 'Clientes',
                      style: Tipo.tituloTela,
                    ),
                    const Spacer(),
                    if (widget.aoNovoCliente != null)
                      GestureDetector(
                        onTap: widget.aoNovoCliente,
                        child: Container(
                          height: 40,
                          padding: const EdgeInsets.symmetric(horizontal: 14.3),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Cores.texto,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Novo cliente',
                            style: Tipo.botao.copyWith(color: Colors.white),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              CampoBusca(
                controller: vm.busca,
                dica: 'Nome, CPF ou e-mail',
                aoMudar: vm.aoDigitar,
                altura: 50.7,
              ),
              const SizedBox(height: 14.6),
              if (vm.erro != null)
                EstadoErro(vm.erro!, aoTentarDeNovo: vm.carregar)
              else if (vm.carregando && vm.lista.isEmpty)
                const EstadoCarregando()
              else if (vm.lista.isEmpty)
                const EstadoVazio('Nenhum cliente encontrado')
              else
                for (final (i, c) in vm.lista.indexed) ...[
                  if (i > 0) const SizedBox(height: 10),
                  ClienteCard(resumo: c, onTap: () => widget.aoAbrirCliente(c)),
                ],
            ],
          ),
        ),
      ),
    );
    return widget.modoSelecao ? Scaffold(body: conteudo) : conteudo;
  }
}

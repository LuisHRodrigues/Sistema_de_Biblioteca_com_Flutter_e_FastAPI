import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/acervo_repository.dart';
import '../../data/repositories/cliente_repository.dart';
import '../../data/repositories/emprestimo_repository.dart';
import '../../domain/models/cliente_resumo.dart';
import '../../domain/models/livro.dart';
import '../../domain/models/usuario.dart';
import '../cliente/acervo/view_models/acervo_view_model.dart';
import '../cliente/acervo/widgets/acervo_screen.dart';
import '../core/sessao/sessao_view_model.dart';
import '../core/widgets/com_view_model.dart';
import '../core/widgets/shell_com_abas.dart';
import '../core/widgets/voltar.dart';
import 'bibliotecario_itens.dart';
import 'cadastrar_livro/view_models/cadastrar_livro_view_model.dart';
import 'cadastrar_livro/widgets/cadastrar_livro_screen.dart';
import 'clientes/view_models/cliente_form_view_model.dart';
import 'clientes/view_models/clientes_view_model.dart';
import 'clientes/widgets/cliente_form_screen.dart';
import 'clientes/widgets/clientes_screen.dart';
import 'devolver/view_models/devolver_view_model.dart';
import 'devolver/widgets/devolver_screen.dart';
import 'devolver/widgets/leitor_codigo_screen.dart';
import 'emprestar/view_models/emprestar_view_model.dart';
import 'emprestar/widgets/emprestar_screen.dart';
import 'exemplares/view_models/exemplares_view_model.dart';
import 'exemplares/widgets/exemplares_screen.dart';
import 'inicio/view_models/inicio_view_model.dart';
import 'inicio/widgets/inicio_screen.dart';

export 'bibliotecario_itens.dart';

/// Área do bibliotecário: Início, Emprestar, Devolver, Acervo e Clientes.
class BibliotecarioShell extends StatefulWidget {
  const BibliotecarioShell({super.key});

  @override
  State<BibliotecarioShell> createState() => _BibliotecarioShellState();
}

class _BibliotecarioShellState extends State<BibliotecarioShell> {
  final _abas = ControladorAbas();

  @override
  void dispose() {
    _abas.dispose();
    super.dispose();
  }

  Future<ClienteResumo?> _escolherCliente(BuildContext context) =>
      Navigator.of(context).push<ClienteResumo>(
        MaterialPageRoute(
          builder: (_) => ComViewModel(
            criar: (ctx) =>
                ClientesViewModel(clientes: ctx.read<ClienteRepository>()),
            builder: (ctx, vm) => ClientesScreen(
              viewModel: vm,
              modoSelecao: true,
              aoAbrirCliente: (c) => Navigator.of(ctx).pop(c),
            ),
          ),
        ),
      );

  Future<void> _abrirFormCliente(
    BuildContext context,
    ClientesViewModel lista, [
    Usuario? cliente,
  ]) async {
    final mudou = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ComViewModel(
          criar: (ctx) => ClienteFormViewModel(
            clientes: ctx.read<ClienteRepository>(),
            cliente: cliente,
          ),
          builder: (_, vm) => ClienteFormScreen(viewModel: vm),
        ),
      ),
    );
    if (mudou == true) await lista.carregar();
  }

  void _abrirExemplares(BuildContext context, Livro livro, int indiceCapa) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ComViewModel(
          criar: (ctx) => ExemplaresViewModel(
            acervo: ctx.read<AcervoRepository>(),
            livro: livro,
          ),
          builder: (_, vm) =>
              ExemplaresScreen(viewModel: vm, indiceCapa: indiceCapa),
        ),
      ),
    );
  }

  void _escolherLivro(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          body: ComViewModel(
            criar: (ctx) =>
                AcervoViewModel(acervo: ctx.read<AcervoRepository>()),
            builder: (ctx, vm) => AcervoScreen(
              viewModel: vm,
              titulo: 'Exemplares',
              voltar: const BotaoVoltar(),
              aoAbrirLivro: (livro) =>
                  _abrirExemplares(ctx, livro, vm.indiceDe(livro)),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ShellComAbas(
      itens: itensBibliotecario,
      recuoIndicador: 3,
      centroIcones: 23.6,
      controlador: _abas,
      abas: [
        (_) => ComViewModel(
          criar: (ctx) => InicioViewModel(
            sessao: ctx.read<SessaoViewModel>(),
            emprestimos: ctx.read<EmprestimoRepository>(),
          ),
          builder: (_, vm) => InicioScreen(
            viewModel: vm,
            aoNovoEmprestimo: () => _abas.ir(AbaBibliotecario.emprestar),
            aoRegistrarDevolucao: () => _abas.ir(AbaBibliotecario.devolver),
          ),
        ),
        (_) => ComViewModel(
          criar: (ctx) => EmprestarViewModel(
            acervo: ctx.read<AcervoRepository>(),
            emprestimos: ctx.read<EmprestimoRepository>(),
          ),
          builder: (_, vm) =>
              EmprestarScreen(viewModel: vm, escolherCliente: _escolherCliente),
        ),
        (_) => ComViewModel(
          criar: (ctx) =>
              DevolverViewModel(emprestimos: ctx.read<EmprestimoRepository>()),
          builder: (_, vm) => DevolverScreen(
            viewModel: vm,
            lerComCamera: (ctx) =>
                Navigator.of(ctx, rootNavigator: true).push<String>(
                  MaterialPageRoute(builder: (_) => const LeitorCodigoScreen()),
                ),
          ),
        ),
        (_) => ComViewModel(
          criar: (ctx) =>
              CadastrarLivroViewModel(acervo: ctx.read<AcervoRepository>()),
          builder: (ctx, vm) => CadastrarLivroScreen(
            viewModel: vm,
            aoVerExemplares: () => _escolherLivro(ctx),
            aoCadastrar: (livro) => _abrirExemplares(ctx, livro, 0),
          ),
        ),
        (_) => ComViewModel(
          criar: (ctx) =>
              ClientesViewModel(clientes: ctx.read<ClienteRepository>()),
          builder: (ctx, vm) => ClientesScreen(
            viewModel: vm,
            aoNovoCliente: () => _abrirFormCliente(ctx, vm),
            aoAbrirCliente: (c) => _abrirFormCliente(ctx, vm, c.cliente),
          ),
        ),
      ],
    );
  }
}

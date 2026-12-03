import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/acervo_repository.dart';
import '../../data/repositories/cliente_repository.dart';
import '../../data/repositories/emprestimo_repository.dart';
import '../../data/services/aviso_de_mudancas.dart';
import '../../domain/models/cliente_resumo.dart';
import '../../domain/models/livro.dart';
import '../../domain/models/usuario.dart';
import '../cliente/acervo/view_models/acervo_view_model.dart';
import '../cliente/acervo/widgets/acervo_screen.dart';
import '../core/sessao/sessao_view_model.dart';
import '../core/transicoes.dart';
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
import 'emprestar/view_models/emprestar_view_model.dart';
import 'emprestar/widgets/emprestar_screen.dart';
import 'exemplares/view_models/exemplares_view_model.dart';
import 'exemplares/widgets/exemplares_screen.dart';
import 'inicio/view_models/inicio_view_model.dart';
import 'inicio/widgets/inicio_screen.dart';

export 'bibliotecario_itens.dart';

/// Área do bibliotecário: Início, Emprestar, Devolver, Acervo e Clientes.
class BibliotecarioShell extends StatelessWidget {
  const BibliotecarioShell({super.key});

  /// Abre a lista de clientes para escolher um; devolve o escolhido com pop.
  static Future<ClienteResumo?> _escolherCliente(BuildContext context) =>
      Navigator.of(context).push<ClienteResumo>(
        RotaEscolha(
          builder: (_) => ChangeNotifierProvider(
            create: (ctx) => ClientesViewModel(
              clientes: ctx.read<ClienteRepository>(),
              avisos: ctx.read<AvisoDeMudancas>(),
            ),
            builder: (ctx, _) => ClientesScreen(
              modoSelecao: true,
              aoAbrirCliente: (c) => Navigator.of(ctx).pop(c),
            ),
          ),
        ),
      );

  static Future<void> _abrirFormCliente(
    BuildContext context, [
    Usuario? cliente,
  ]) async {
    final lista = context.read<ClientesViewModel>();
    Widget tela(BuildContext _) => ChangeNotifierProvider(
      create: (ctx) => ClienteFormViewModel(
        clientes: ctx.read<ClienteRepository>(),
        cliente: cliente,
      ),
      child: const ClienteFormScreen(),
    );
    // Novo cliente sobe como uma folha; editar entra como detalhe.
    final mudou = await Navigator.of(context).push<bool>(
      cliente == null ? RotaEscolha(builder: tela) : RotaDetalhe(builder: tela),
    );
    if (mudou == true) await lista.carregar();
  }

  static void _abrirExemplares(
    BuildContext context,
    Livro livro,
    int indiceCapa,
  ) {
    Navigator.of(context).push(
      RotaDetalhe<void>(
        builder: (_) => ChangeNotifierProvider(
          create: (ctx) => ExemplaresViewModel(
            acervo: ctx.read<AcervoRepository>(),
            livro: livro,
            avisos: ctx.read<AvisoDeMudancas>(),
          ),
          child: ExemplaresScreen(indiceCapa: indiceCapa),
        ),
      ),
    );
  }

  static void _escolherLivro(BuildContext context) {
    Navigator.of(context).push(
      RotaEscolha<void>(
        builder: (_) => Scaffold(
          body: ChangeNotifierProvider(
            create: (ctx) => AcervoViewModel(
              acervo: ctx.read<AcervoRepository>(),
              avisos: ctx.read<AvisoDeMudancas>(),
            ),
            builder: (ctx, _) => AcervoScreen(
              titulo: 'Exemplares',
              voltar: const BotaoVoltar(),
              aoAbrirLivro: (livro) => _abrirExemplares(
                ctx,
                livro,
                ctx.read<AcervoViewModel>().indiceDe(livro),
              ),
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
      abas: [
        (_) => ChangeNotifierProvider(
          create: (ctx) => InicioViewModel(
            sessao: ctx.read<SessaoViewModel>(),
            emprestimos: ctx.read<EmprestimoRepository>(),
            avisos: ctx.read<AvisoDeMudancas>(),
          ),
          builder: (ctx, _) => InicioScreen(
            aoNovoEmprestimo: () =>
                DefaultTabController.of(ctx)
                    .animateTo(AbaBibliotecario.emprestar),
            aoRegistrarDevolucao: () =>
                DefaultTabController.of(ctx)
                    .animateTo(AbaBibliotecario.devolver),
          ),
        ),
        (_) => ChangeNotifierProvider(
          create: (ctx) => EmprestarViewModel(
            acervo: ctx.read<AcervoRepository>(),
            emprestimos: ctx.read<EmprestimoRepository>(),
            avisos: ctx.read<AvisoDeMudancas>(),
          ),
          child: const EmprestarScreen(escolherCliente: _escolherCliente),
        ),
        (_) => ChangeNotifierProvider(
          create: (ctx) => DevolverViewModel(
            emprestimos: ctx.read<EmprestimoRepository>(),
            avisos: ctx.read<AvisoDeMudancas>(),
          ),
          child: const DevolverScreen(),
        ),
        (_) => ChangeNotifierProvider(
          create: (ctx) =>
              CadastrarLivroViewModel(acervo: ctx.read<AcervoRepository>()),
          builder: (ctx, _) => CadastrarLivroScreen(
            aoVerExemplares: () => _escolherLivro(ctx),
            aoCadastrar: (livro) => _abrirExemplares(ctx, livro, 0),
          ),
        ),
        (_) => ChangeNotifierProvider(
          create: (ctx) => ClientesViewModel(
            clientes: ctx.read<ClienteRepository>(),
            avisos: ctx.read<AvisoDeMudancas>(),
          ),
          builder: (ctx, _) => ClientesScreen(
            aoNovoCliente: () => _abrirFormCliente(ctx),
            aoAbrirCliente: (c) => _abrirFormCliente(ctx, c.cliente),
          ),
        ),
      ],
    );
  }
}

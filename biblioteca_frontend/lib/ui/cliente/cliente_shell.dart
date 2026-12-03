import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/acervo_repository.dart';
import '../../data/repositories/emprestimo_repository.dart';
import '../../data/repositories/multa_repository.dart';
import '../../data/repositories/reserva_repository.dart';
import '../../data/services/aviso_de_mudancas.dart';
import '../../domain/models/livro.dart';
import '../core/sessao/sessao_view_model.dart';
import '../core/widgets/barra_navegacao.dart';
import '../core/widgets/icones.dart';
import '../core/transicoes.dart';
import '../core/widgets/shell_com_abas.dart';
import 'acervo/view_models/acervo_view_model.dart';
import 'acervo/widgets/acervo_screen.dart';
import 'conta/view_models/conta_view_model.dart';
import 'conta/widgets/conta_screen.dart';
import 'emprestimos/view_models/emprestimos_view_model.dart';
import 'emprestimos/widgets/emprestimos_screen.dart';
import 'livro/view_models/livro_view_model.dart';
import 'livro/widgets/livro_screen.dart';
import 'reservas/view_models/reservas_view_model.dart';
import 'reservas/widgets/reservas_screen.dart';

const itensCliente = [
  ItemNavegacao(TipoIcone.colunas, 'Acervo'),
  ItemNavegacao(TipoIcone.marcador, 'Reservas'),
  ItemNavegacao(TipoIcone.calendario, 'Empréstimos'),
  ItemNavegacao(TipoIcone.usuario, 'Conta'),
];

/// Área do cliente: Acervo, Reservas, Empréstimos e Conta.
class ClienteShell extends StatelessWidget {
  const ClienteShell({super.key});

  void _abrirLivro(BuildContext context, Livro livro, int indiceCapa) {
    Navigator.of(context).push(
      RotaDetalhe<void>(
        builder: (_) => ChangeNotifierProvider(
          create: (ctx) => LivroViewModel(
            acervo: ctx.read<AcervoRepository>(),
            reservas: ctx.read<ReservaRepository>(),
            livro: livro,
            avisos: ctx.read<AvisoDeMudancas>(),
          ),
          child: LivroScreen(indiceCapa: indiceCapa),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final usuario = context.watch<SessaoViewModel>().usuario;
    return ShellComAbas(
      itens: itensCliente,
      recuoIndicador: 9,
      centroIcones: 22.0,
      abas: [
        (_) => ChangeNotifierProvider(
          create: (ctx) => AcervoViewModel(
            acervo: ctx.read<AcervoRepository>(),
            avisos: ctx.read<AvisoDeMudancas>(),
          ),
          builder: (ctx, _) => AcervoScreen(
            saudacao: 'Olá, ${usuario?.primeiroNome ?? ''}',
            aoAbrirLivro: (livro) => _abrirLivro(
              ctx,
              livro,
              ctx.read<AcervoViewModel>().indiceDe(livro),
            ),
          ),
        ),
        (_) => ChangeNotifierProvider(
          create: (ctx) => ReservasViewModel(
            reservas: ctx.read<ReservaRepository>(),
            avisos: ctx.read<AvisoDeMudancas>(),
          ),
          child: const ReservasScreen(),
        ),
        (_) => ChangeNotifierProvider(
          create: (ctx) => EmprestimosViewModel(
            emprestimos: ctx.read<EmprestimoRepository>(),
            avisos: ctx.read<AvisoDeMudancas>(),
          ),
          child: const EmprestimosScreen(),
        ),
        (_) => ChangeNotifierProvider(
          create: (ctx) => ContaViewModel(
            sessao: ctx.read<SessaoViewModel>(),
            multas: ctx.read<MultaRepository>(),
            emprestimos: ctx.read<EmprestimoRepository>(),
            avisos: ctx.read<AvisoDeMudancas>(),
          ),
          child: const ContaScreen(),
        ),
      ],
    );
  }
}

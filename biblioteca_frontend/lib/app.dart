import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'data/repositories/acervo_repository.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/cliente_repository.dart';
import 'data/repositories/emprestimo_repository.dart';
import 'data/repositories/multa_repository.dart';
import 'data/repositories/reserva_repository.dart';
import 'data/services/api_client.dart';
import 'domain/models/usuario.dart';
import 'ui/auth/login/view_models/login_view_model.dart';
import 'ui/auth/login/widgets/login_screen.dart';
import 'ui/auth/recuperar_senha/view_models/recuperar_senha_view_model.dart';
import 'ui/auth/recuperar_senha/widgets/recuperar_senha_screen.dart';
import 'ui/bibliotecario/bibliotecario_shell.dart';
import 'ui/cliente/cliente_shell.dart';
import 'ui/core/sessao/sessao_view_model.dart';
import 'ui/core/theme/tema.dart';
import 'ui/core/widgets/com_view_model.dart';

/// Monta as dependências (camada de dados) e o app.
class BibliotecaApp extends StatelessWidget {
  const BibliotecaApp({super.key, required this.api});

  final ApiClient api;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthRepository>(create: (_) => AuthRepositoryApi(api)),
        Provider<AcervoRepository>(create: (_) => AcervoRepositoryApi(api)),
        Provider<EmprestimoRepository>(
          create: (_) => EmprestimoRepositoryApi(api),
        ),
        Provider<ReservaRepository>(create: (_) => ReservaRepositoryApi(api)),
        Provider<MultaRepository>(create: (_) => MultaRepositoryApi(api)),
        Provider<ClienteRepository>(create: (_) => ClienteRepositoryApi(api)),
        ChangeNotifierProvider(
          create: (ctx) => SessaoViewModel(ctx.read<AuthRepository>()),
        ),
      ],
      child: MaterialApp(
        title: 'Biblioteca',
        debugShowCheckedModeBanner: false,
        theme: criarTema(),
        home: const _Raiz(),
      ),
    );
  }
}

/// Mostra o login ou a área certa conforme o tipo do usuário logado.
class _Raiz extends StatelessWidget {
  const _Raiz();

  @override
  Widget build(BuildContext context) {
    final usuario = context.watch<SessaoViewModel>().usuario;
    return switch (usuario?.tipo) {
      null => ComViewModel(
        criar: (ctx) => LoginViewModel(
          auth: ctx.read<AuthRepository>(),
          sessao: ctx.read<SessaoViewModel>(),
        ),
        builder: (ctx, vm) => LoginScreen(
          viewModel: vm,
          aoEsquecerSenha: () => Navigator.of(ctx).push(
            MaterialPageRoute<void>(
              builder: (_) => ComViewModel(
                criar: (c) =>
                    RecuperarSenhaViewModel(auth: c.read<AuthRepository>()),
                builder: (_, rvm) => RecuperarSenhaScreen(viewModel: rvm),
              ),
            ),
          ),
        ),
      ),
      TipoUsuario.cliente => const ClienteShell(),
      TipoUsuario.bibliotecario => const BibliotecarioShell(),
    };
  }
}

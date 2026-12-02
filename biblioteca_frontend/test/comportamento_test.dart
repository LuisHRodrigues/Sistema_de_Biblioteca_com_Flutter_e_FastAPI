import 'package:biblioteca_frontend/data/repositories/auth_repository.dart';
import 'package:biblioteca_frontend/data/repositories/sessao_repository.dart';
import 'package:biblioteca_frontend/data/services/api_client.dart';
import 'package:biblioteca_frontend/domain/models/usuario.dart';
import 'package:biblioteca_frontend/ui/auth/login/view_models/login_view_model.dart';
import 'package:biblioteca_frontend/ui/auth/login/widgets/login_screen.dart';
import 'package:biblioteca_frontend/ui/cliente/cliente_shell.dart';
import 'package:biblioteca_frontend/ui/core/sessao/sessao_view_model.dart';
import 'package:biblioteca_frontend/ui/core/validadores.dart';
import 'package:biblioteca_frontend/ui/core/widgets/shell_com_abas.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'telas/fakes.dart';

/// Conta quantas vezes o login foi chamado (para saber se o Form barrou o envio).
class _AuthContador extends AuthFake {
  int chamadas = 0;

  @override
  Future<Usuario> entrar(String email, String senha) async {
    chamadas++;
    return luis;
  }
}

void main() {
  group('Validar', () {
    test('e-mail', () {
      expect(Validar.email(''), 'Informe o e-mail');
      expect(Validar.email('luis'), 'E-mail inválido');
      expect(Validar.email('luis@email.com'), isNull);
    });

    test('ISBN-13 com dígito verificador', () {
      expect(Validar.isbn('978-85-359-0277-8'), isNull);
      expect(Validar.isbn('978-85-359-0277-9'), 'ISBN-13 inválido');
    });

    test('CPF com dígitos verificadores', () {
      expect(Validar.cpf('529.982.247-25'), isNull);
      expect(Validar.cpf('529.982.247-26'), 'CPF inválido');
      expect(Validar.cpf('111.111.111-11'), 'CPF inválido');
    });

    test('senha nova', () {
      expect(Validar.senhaNova()('123'), 'Mínimo de 6 caracteres');
      expect(Validar.senhaNova(opcional: true)(''), isNull);
    });
  });

  testWidgets('Form do login barra o envio com campos inválidos', (
    tester,
  ) async {
    final auth = _AuthContador();
    final vm = LoginViewModel(auth: auth, sessao: SessaoViewModel(auth));
    await tester.pumpWidget(
      MaterialApp(
        home: ChangeNotifierProvider.value(
          value: vm,
          child: LoginScreen(aoEsquecerSenha: () {}),
        ),
      ),
    );

    await tester.tap(find.text('Entrar'));
    await tester.pump();
    expect(find.text('Informe o e-mail'), findsOneWidget);
    expect(find.text('Informe a senha'), findsOneWidget);
    expect(auth.chamadas, 0);

    await tester.enterText(find.byType(TextField).at(0), 'luis@email.com');
    await tester.enterText(find.byType(TextField).at(1), '12345678');
    await tester.tap(find.text('Entrar'));
    await tester.pump();
    expect(find.text('Informe o e-mail'), findsNothing);
    expect(auth.chamadas, 1);
  });

  testWidgets('Abas: trocar pela barra e manter o estado de cada aba', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ShellComAbas(
          itens: itensCliente,
          recuoIndicador: 9,
          centroIcones: 22,
          abas: [
            for (final nome in ['Acervo', 'Reservas', 'Empréstimos', 'Conta'])
              (_) => _Contador(nome),
          ],
        ),
      ),
    );
    expect(find.text('Acervo: 0'), findsOneWidget);
    await tester.tap(find.text('Acervo: 0'));
    await tester.pump();
    expect(find.text('Acervo: 1'), findsOneWidget);

    await tester.tap(find.text('Reservas'));
    await tester.pumpAndSettle();
    expect(find.text('Reservas: 0'), findsOneWidget);

    // Voltou para o Acervo: o contador continua em 1 (aba mantida viva).
    await tester.tap(find.text('Acervo').last);
    await tester.pumpAndSettle();
    expect(find.text('Acervo: 1'), findsOneWidget);
  });

  group('Persistência da sessão (shared_preferences)', () {
    test('login salva; restaurar devolve o usuário e o token', () async {
      SharedPreferences.setMockInitialValues({});
      final api = ApiClient(
        baseUrl: 'http://api',
        cliente: MockClient(
          (_) async => http.Response(
            '{"access_token": "abc", "usuario": {"id": 1, "nome": "Luis", '
            '"email": "luis@email.com", "tipo": "cliente"}}',
            200,
          ),
        ),
      );
      await AuthRepositoryApi(
        api,
        SessaoRepositoryPrefs(),
      ).entrar('luis@email.com', '123456');

      // "Reabre o app": cliente de API novo, sem token.
      final novaApi = ApiClient(baseUrl: 'http://api');
      final auth = AuthRepositoryApi(novaApi, SessaoRepositoryPrefs());
      final usuario = await auth.restaurar();
      expect(usuario?.nome, 'Luis');
      expect(novaApi.token, 'abc');

      await auth.sair();
      expect(await auth.restaurar(), isNull);
      expect(novaApi.token, isNull);
    });

    test('token recusado pela API (401) encerra a sessão', () async {
      SharedPreferences.setMockInitialValues({});
      final api = ApiClient(
        baseUrl: 'http://api',
        cliente: MockClient((_) async => http.Response('{}', 401)),
      )..token = 'expirado';
      final sessao = SessaoViewModel(
        AuthRepositoryApi(api, SessaoRepositoryPrefs()),
      )..entrou(luis);
      api.aoExpirarSessao = sessao.sair;

      await expectLater(api.get('/livros'), throwsA(isA<ApiException>()));
      expect(sessao.usuario, isNull);
    });
  });
}

class _Contador extends StatefulWidget {
  const _Contador(this.nome);

  final String nome;

  @override
  State<_Contador> createState() => _ContadorState();
}

class _ContadorState extends State<_Contador> {
  int _n = 0;

  @override
  Widget build(BuildContext context) => Center(
    child: TextButton(
      onPressed: () => setState(() => _n++),
      child: Text('${widget.nome}: $_n'),
    ),
  );
}

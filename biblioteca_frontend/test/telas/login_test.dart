import 'package:biblioteca_frontend/ui/auth/login/view_models/login_view_model.dart';
import 'package:biblioteca_frontend/ui/auth/login/widgets/login_screen.dart';
import 'package:biblioteca_frontend/ui/core/sessao/sessao_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'fakes.dart';
import 'harness.dart';

void main() {
  testWidgets('01 login', (tester) async {
    final auth = AuthFake();
    final vm = LoginViewModel(auth: auth, sessao: SessaoViewModel(auth));
    vm.email.text = 'luis@email.com';
    vm.senha.text = '12345678';
    await capturarTela(
      tester,
      ChangeNotifierProvider.value(
        value: vm,
        child: LoginScreen(aoEsquecerSenha: () {}),
      ),
      '01_login',
    );
  });
}

import 'package:biblioteca_frontend/ui/auth/recuperar_senha/view_models/recuperar_senha_view_model.dart';
import 'package:biblioteca_frontend/ui/auth/recuperar_senha/widgets/recuperar_senha_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'fakes.dart';
import 'harness.dart';

void main() {
  testWidgets('02 recuperar senha', (tester) async {
    final vm = RecuperarSenhaViewModel(auth: AuthFake());
    vm.email.text = 'luis@email.com';
    await capturarTela(
      tester,
      ChangeNotifierProvider.value(value: vm, child: RecuperarSenhaScreen()),
      '02_recuperar_senha',
    );
  });
}

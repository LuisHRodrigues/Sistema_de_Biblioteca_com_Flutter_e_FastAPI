import 'package:biblioteca_frontend/ui/cliente/acervo/view_models/acervo_view_model.dart';
import 'package:biblioteca_frontend/ui/cliente/acervo/widgets/acervo_screen.dart';
import 'package:biblioteca_frontend/ui/cliente/cliente_shell.dart';
import 'package:biblioteca_frontend/domain/models/multa.dart';
import 'package:biblioteca_frontend/ui/cliente/conta/view_models/conta_view_model.dart';
import 'package:biblioteca_frontend/ui/cliente/conta/widgets/conta_screen.dart';
import 'package:biblioteca_frontend/ui/core/sessao/sessao_view_model.dart';
import 'package:biblioteca_frontend/ui/cliente/emprestimos/view_models/emprestimos_view_model.dart';
import 'package:biblioteca_frontend/ui/cliente/emprestimos/widgets/emprestimos_screen.dart';
import 'package:biblioteca_frontend/ui/cliente/livro/view_models/livro_view_model.dart';
import 'package:biblioteca_frontend/ui/cliente/livro/widgets/livro_screen.dart';
import 'package:biblioteca_frontend/ui/cliente/reservas/view_models/reservas_view_model.dart';
import 'package:biblioteca_frontend/ui/cliente/reservas/widgets/reservas_screen.dart';
import 'package:biblioteca_frontend/ui/core/widgets/shell_com_abas.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';
import 'harness.dart';

/// Shell do cliente com só a aba [indice] preenchida (as outras ficam vazias).
Widget shellCliente(int indice, WidgetBuilder pagina) => ShellComAbas(
  itens: itensCliente,
  recuoIndicador: 9,
  centroIcones: 22.0,
  abaInicial: indice,
  abas: [
    for (var i = 0; i < 4; i++) i == indice ? pagina : (_) => const SizedBox(),
  ],
);

void main() {
  testWidgets('03 acervo', (tester) async {
    final vm = AcervoViewModel(acervo: AcervoFake());
    await capturarTela(
      tester,
      shellCliente(
        0,
        (_) => ChangeNotifierProvider.value(
          value: vm,
          child: AcervoScreen(saudacao: 'Olá, Luis', aoAbrirLivro: (_) {}),
        ),
      ),
      '03_acervo',
    );
  });

  testWidgets('04 livro', (tester) async {
    final vm = LivroViewModel(
      acervo: AcervoFake(exemplares: exemplaresVidasSecas),
      reservas: ReservaFake(),
      livro: livrosDesign[1],
    );
    await capturarTela(
      tester,
      shellCliente(
        0,
        (_) => ChangeNotifierProvider.value(
          value: vm,
          child: LivroScreen(indiceCapa: 0),
        ),
      ),
      '04_livro',
    );
  });

  testWidgets('05 reservas', (tester) async {
    final vm = ReservasViewModel(reservas: ReservaFake(reservasDesign));
    await capturarTela(
      tester,
      shellCliente(
        1,
        (_) => ChangeNotifierProvider.value(value: vm, child: ReservasScreen()),
      ),
      '05_reservas',
    );
  });

  testWidgets('06 emprestimos', (tester) async {
    final vm = EmprestimosViewModel(
      emprestimos: EmprestimoFake(meus: emprestimosAbertosDesign),
    );
    await capturarTela(
      tester,
      shellCliente(
        2,
        (_) =>
            ChangeNotifierProvider.value(value: vm, child: EmprestimosScreen()),
      ),
      '06_emprestimos',
    );
  });

  testWidgets('07 conta', (tester) async {
    final sessao = SessaoViewModel(AuthFake())..entrou(luis);
    final vm = ContaViewModel(
      sessao: sessao,
      multas: MultaFake(const [
        Multa(
          id: 1,
          emprestimoId: 8,
          valor: 6,
          paga: false,
          titulo: 'O Cortiço',
          diasAtraso: 3,
        ),
      ]),
      emprestimos: EmprestimoFake(meus: historicoDesign),
    );
    await capturarTela(
      tester,
      shellCliente(
        3,
        (_) => ChangeNotifierProvider.value(value: vm, child: ContaScreen()),
      ),
      '07_conta',
    );
  });
}

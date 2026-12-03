import 'package:biblioteca_frontend/ui/bibliotecario/bibliotecario_itens.dart';
import 'package:biblioteca_frontend/ui/bibliotecario/cadastrar_livro/view_models/cadastrar_livro_view_model.dart';
import 'package:biblioteca_frontend/ui/bibliotecario/cadastrar_livro/widgets/cadastrar_livro_screen.dart';
import 'package:biblioteca_frontend/ui/bibliotecario/clientes/view_models/clientes_view_model.dart';
import 'package:biblioteca_frontend/ui/bibliotecario/clientes/widgets/clientes_screen.dart';
import 'package:biblioteca_frontend/ui/bibliotecario/devolver/view_models/devolver_view_model.dart';
import 'package:biblioteca_frontend/ui/bibliotecario/devolver/widgets/devolver_screen.dart';
import 'package:biblioteca_frontend/ui/bibliotecario/emprestar/view_models/emprestar_view_model.dart';
import 'package:biblioteca_frontend/ui/bibliotecario/emprestar/widgets/emprestar_screen.dart';
import 'package:biblioteca_frontend/ui/bibliotecario/exemplares/view_models/exemplares_view_model.dart';
import 'package:biblioteca_frontend/ui/bibliotecario/exemplares/widgets/exemplares_screen.dart';
import 'package:biblioteca_frontend/ui/bibliotecario/inicio/view_models/inicio_view_model.dart';
import 'package:biblioteca_frontend/ui/bibliotecario/inicio/widgets/inicio_screen.dart';
import 'package:biblioteca_frontend/ui/core/sessao/sessao_view_model.dart';
import 'package:biblioteca_frontend/ui/core/widgets/shell_com_abas.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';
import 'harness.dart';

Widget shellBib(int indice, WidgetBuilder pagina) => ShellComAbas(
  itens: itensBibliotecario,
  recuoIndicador: 3,
  centroIcones: 23.6,
  abaInicial: indice,
  abas: [
    for (var i = 0; i < 5; i++) i == indice ? pagina : (_) => const SizedBox(),
  ],
);

SessaoViewModel sessaoAna() => SessaoViewModel(AuthFake())..entrou(ana);

void main() {
  testWidgets('08 inicio', (tester) async {
    final vm = InicioViewModel(
      sessao: sessaoAna(),
      emprestimos: EmprestimoFake(painelFake: painelDesign),
    );
    await capturarTela(
      tester,
      shellBib(
        0,
        (_) => ChangeNotifierProvider.value(
          value: vm,
          child: InicioScreen(
            aoNovoEmprestimo: () {},
            aoRegistrarDevolucao: () {},
            agora: DateTime(2026, 11, 27, 9),
          ),
        ),
      ),
      '08_inicio',
    );
  });

  testWidgets('09 emprestar', (tester) async {
    final vm = EmprestarViewModel(
      acervo: AcervoFake(),
      emprestimos: EmprestimoFake(),
      hoje: () => DateTime(2026, 11, 30),
    );
    vm.escolherCliente(clientesDesign[0]);
    vm.codigo.text = '2210';
    await vm.buscarExemplar();
    await capturarTela(
      tester,
      shellBib(
        1,
        (_) => ChangeNotifierProvider.value(
          value: vm,
          child: EmprestarScreen(escolherCliente: (_) async => null),
        ),
      ),
      '09_emprestar',
    );
  });

  testWidgets('13 clientes', (tester) async {
    final vm = ClientesViewModel(clientes: ClienteFake());
    await capturarTela(
      tester,
      shellBib(
        4,
        (_) => ChangeNotifierProvider.value(
          value: vm,
          child: ClientesScreen(aoAbrirCliente: (_) {}, aoNovoCliente: () {}),
        ),
      ),
      '13_clientes',
    );
  });

  testWidgets('10 devolver', (tester) async {
    final vm = DevolverViewModel(
      emprestimos: EmprestimoFake(
        devolucao: devolucaoDesign,
        ativos: emprestimosAtivosBiblioteca,
      ),
    );
    vm.codigo.text = '1041';
    await vm.registrar();
    await capturarTela(
      tester,
      shellBib(
        2,
        (_) => ChangeNotifierProvider.value(
          value: vm,
          child: const DevolverScreen(),
        ),
      ),
      '10_devolver',
    );
  });

  testWidgets('11 cadastrar livro', (tester) async {
    final vm = CadastrarLivroViewModel(acervo: AcervoFake())
      ..isbn.text = '978-85-7232-144-9'
      ..titulo.text = 'Memórias Póstumas de Brás Cubas'
      ..autor.text = 'Machado de Assis'
      ..ano.text = '1881'
      ..mudarExemplares(1);
    await capturarTela(
      tester,
      shellBib(
        3,
        (_) => ChangeNotifierProvider.value(
          value: vm,
          child: CadastrarLivroScreen(
            aoVerExemplares: () {},
            aoCadastrar: (_) {},
          ),
        ),
      ),
      '11_cadastrar_livro',
    );
  });

  testWidgets('12 exemplares', (tester) async {
    final vm = ExemplaresViewModel(
      acervo: AcervoFake(exemplares: exemplaresDomCasmurro),
      livro: livrosDesign[0],
    );
    await capturarTela(
      tester,
      shellBib(
        3,
        (_) => ChangeNotifierProvider.value(
          value: vm,
          child: ExemplaresScreen(indiceCapa: 0),
        ),
      ),
      '12_exemplares',
    );
  });
}

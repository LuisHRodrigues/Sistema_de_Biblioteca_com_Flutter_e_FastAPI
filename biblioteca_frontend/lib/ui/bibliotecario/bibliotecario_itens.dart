import '../core/widgets/barra_navegacao.dart';
import '../core/widgets/icones.dart';

const itensBibliotecario = [
  ItemNavegacao(TipoIcone.casa, 'Início'),
  ItemNavegacao(TipoIcone.setaDireita, 'Emprestar'),
  ItemNavegacao(TipoIcone.setaEsquerda, 'Devolver'),
  ItemNavegacao(TipoIcone.colunas, 'Acervo'),
  ItemNavegacao(TipoIcone.usuarios, 'Clientes'),
];

/// Índices das abas, usados pelos atalhos do Início.
abstract final class AbaBibliotecario {
  static const inicio = 0;
  static const emprestar = 1;
  static const devolver = 2;
  static const acervo = 3;
  static const clientes = 4;
}

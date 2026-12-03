import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../domain/models/livro.dart';
import '../../../core/theme/cores.dart';
import '../../../core/theme/tipografia.dart';
import '../../../core/widgets/campo_busca.dart';
import '../../../core/widgets/chip_filtro.dart';
import '../../../core/widgets/estado.dart';
import '../view_models/acervo_view_model.dart';
import 'livro_card.dart';

class AcervoScreen extends StatefulWidget {
  const AcervoScreen({
    super.key,
    required this.aoAbrirLivro,
    this.titulo = 'Acervo',
    this.saudacao,
    this.voltar,
  });

  final ValueChanged<Livro> aoAbrirLivro;
  final String titulo;

  /// "Olá, Luis" no canto direito (só na área do cliente).
  final String? saudacao;

  /// Botão de voltar no lugar da saudação (quando a lista é usada para escolher um livro).
  final Widget? voltar;

  @override
  State<AcervoScreen> createState() => _AcervoScreenState();
}

class _AcervoScreenState extends State<AcervoScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<AcervoViewModel>().carregar(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Consumer<AcervoViewModel>(
        builder: (context, vm, _) {
          final livros = vm.livros;
          return RefreshIndicator(
            onRefresh: vm.carregar,
            color: Cores.texto,
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                  sliver: SliverList.list(
                    children: [
                      Row(
                        children: [
                          if (widget.voltar != null) ...[
                            widget.voltar!,
                            const SizedBox(width: 16),
                          ],
                          Text(widget.titulo, style: Tipo.tituloTela),
                          const Spacer(),
                          if (widget.saudacao != null)
                            Text(widget.saudacao!, style: Tipo.meta),
                        ],
                      ),
                      const SizedBox(height: 17.3),
                      CampoBusca(
                        controller: vm.busca,
                        dica: 'Título, autor ou ISBN',
                        aoMudar: vm.aoDigitar,
                      ),
                      const SizedBox(height: 15.33),
                      Row(
                        children: [
                          ChipFiltro(
                            'Todos',
                            selecionado: vm.filtro == FiltroAcervo.todos,
                            onTap: () => vm.escolherFiltro(FiltroAcervo.todos),
                          ),
                          const SizedBox(width: 8),
                          ChipFiltro(
                            'Disponíveis',
                            selecionado: vm.filtro == FiltroAcervo.disponiveis,
                            onTap: () =>
                                vm.escolherFiltro(FiltroAcervo.disponiveis),
                          ),
                          const SizedBox(width: 8),
                          ChipFiltro(
                            'Autor',
                            selecionado: vm.filtro == FiltroAcervo.autor,
                            onTap: () => vm.escolherFiltro(FiltroAcervo.autor),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15.33),
                    ],
                  ),
                ),
                if (vm.carregando && livros.isEmpty)
                  const SliverToBoxAdapter(child: EstadoCarregando())
                else if (vm.erro != null)
                  SliverToBoxAdapter(
                    child: EstadoErro(vm.erro!, aoTentarDeNovo: vm.carregar),
                  )
                else if (livros.isEmpty)
                  const SliverToBoxAdapter(
                    child: EstadoVazio('Nenhum livro encontrado'),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                    sliver: SliverList.separated(
                      itemCount: livros.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 11.67),
                      itemBuilder: (context, i) => LivroCard(
                        livro: livros[i],
                        indice: vm.indiceDe(livros[i]),
                        onTap: () => widget.aoAbrirLivro(livros[i]),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

import '../../../domain/models/exemplar.dart';
import '../theme/cores.dart';
import 'badge.dart';

Etiqueta etiquetaExemplar(StatusExemplar status) => switch (status) {
  StatusExemplar.disponivel => const Etiqueta('Disponível', cor: Cores.verde),
  StatusExemplar.emprestado => const Etiqueta('Emprestado', cor: Cores.azul),
  StatusExemplar.indisponivel => const Etiqueta(
    'Indisponível',
    cor: Cores.vermelho,
  ),
};

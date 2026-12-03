import 'emprestimo.dart';

class Painel {
  const Painel({
    required this.emprestimosAtivos,
    required this.emAtraso,
    required this.reservasNaFila,
    required this.multasPendentes,
    required this.devolucoesHoje,
  });

  final int emprestimosAtivos;
  final int emAtraso;
  final int reservasNaFila;
  final int multasPendentes;
  final List<Emprestimo> devolucoesHoje;

  factory Painel.fromJson(Map<String, dynamic> json) => Painel(
    emprestimosAtivos: json['emprestimos_ativos'] as int,
    emAtraso: json['em_atraso'] as int,
    reservasNaFila: json['reservas_na_fila'] as int,
    multasPendentes: json['multas_pendentes'] as int,
    devolucoesHoje: [
      for (final e in json['devolucoes_hoje'] as List)
        Emprestimo.fromJson(e as Map<String, dynamic>),
    ],
  );
}

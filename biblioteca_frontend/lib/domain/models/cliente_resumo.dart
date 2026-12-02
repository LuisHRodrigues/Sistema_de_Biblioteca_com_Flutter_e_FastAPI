import 'usuario.dart';

enum SituacaoCliente { regular, multa, atraso }

class ClienteResumo {
  const ClienteResumo({
    required this.cliente,
    required this.emprestimosAtivos,
    required this.emprestimosAtrasados,
    required this.maiorAtrasoDias,
    required this.reservasAtivas,
    required this.multasPendentes,
    required this.multasPendentesTotal,
  });

  final Usuario cliente;
  final int emprestimosAtivos;
  final int emprestimosAtrasados;
  final int maiorAtrasoDias;
  final int reservasAtivas;
  final int multasPendentes;
  final double multasPendentesTotal;

  /// Multa tem prioridade sobre atraso, que tem prioridade sobre "regular".
  SituacaoCliente get situacao {
    if (multasPendentes > 0) return SituacaoCliente.multa;
    if (emprestimosAtrasados > 0) return SituacaoCliente.atraso;
    return SituacaoCliente.regular;
  }

  factory ClienteResumo.fromJson(Map<String, dynamic> json) => ClienteResumo(
    cliente: Usuario.fromJson(json),
    emprestimosAtivos: json['emprestimos_ativos'] as int,
    emprestimosAtrasados: json['emprestimos_atrasados'] as int,
    maiorAtrasoDias: json['maior_atraso_dias'] as int,
    reservasAtivas: json['reservas_ativas'] as int,
    multasPendentes: json['multas_pendentes'] as int,
    multasPendentesTotal: (json['multas_pendentes_total'] as num).toDouble(),
  );
}

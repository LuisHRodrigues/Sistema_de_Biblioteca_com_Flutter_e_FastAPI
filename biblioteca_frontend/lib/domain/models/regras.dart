class Regras {
  const Regras({
    required this.prazoEmprestimoDias,
    required this.maxRenovacoes,
    required this.multaPorDia,
  });

  final int prazoEmprestimoDias;
  final int maxRenovacoes;
  final double multaPorDia;

  static const padrao = Regras(
    prazoEmprestimoDias: 14,
    maxRenovacoes: 2,
    multaPorDia: 1.0,
  );

  factory Regras.fromJson(Map<String, dynamic> json) => Regras(
    prazoEmprestimoDias: json['prazo_emprestimo_dias'] as int,
    maxRenovacoes: json['max_renovacoes'] as int,
    multaPorDia: (json['multa_por_dia'] as num).toDouble(),
  );
}

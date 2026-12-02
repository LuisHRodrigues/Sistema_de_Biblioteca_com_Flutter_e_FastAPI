class Multa {
  const Multa({
    required this.id,
    required this.emprestimoId,
    required this.valor,
    required this.paga,
    required this.titulo,
    required this.diasAtraso,
  });

  final int id;
  final int emprestimoId;
  final double valor;
  final bool paga;
  final String titulo;
  final int diasAtraso;

  factory Multa.fromJson(Map<String, dynamic> json) => Multa(
    id: json['id'] as int,
    emprestimoId: json['emprestimo_id'] as int,
    valor: (json['valor'] as num).toDouble(),
    paga: json['paga'] as bool,
    titulo: (json['titulo'] ?? '') as String,
    diasAtraso: (json['dias_atraso'] ?? 0) as int,
  );
}

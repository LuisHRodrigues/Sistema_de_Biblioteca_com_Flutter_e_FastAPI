import 'datas.dart';

class Emprestimo {
  const Emprestimo({
    required this.id,
    required this.clienteId,
    required this.exemplarCodigo,
    required this.isbn,
    required this.dataEmprestimo,
    required this.dataPrevista,
    required this.renovacoes,
    required this.diasAtraso,
    required this.titulo,
    required this.autor,
    required this.clienteNome,
    this.dataDevolucao,
    this.temFila = false,
    this.capaUrl,
  });

  final int id;
  final int clienteId;
  final String exemplarCodigo;
  final String isbn;
  final DateTime dataEmprestimo;
  final DateTime dataPrevista;
  final DateTime? dataDevolucao;
  final int renovacoes;
  final int diasAtraso;
  final String titulo;
  final String autor;
  final String clienteNome;
  final String? capaUrl;

  /// Há fila de reserva. Só vem no painel.
  final bool temFila;

  bool get aberto => dataDevolucao == null;
  bool get atrasado => diasAtraso > 0;

  factory Emprestimo.fromJson(Map<String, dynamic> json) => Emprestimo(
    id: json['id'] as int,
    clienteId: json['cliente_id'] as int,
    exemplarCodigo: json['exemplar_codigo'] as String,
    isbn: json['isbn'] as String,
    dataEmprestimo: lerData(json['data_emprestimo'] as String),
    dataPrevista: lerData(json['data_prevista'] as String),
    dataDevolucao: lerDataOpcional(json['data_devolucao']),
    renovacoes: json['renovacoes'] as int,
    diasAtraso: (json['dias_atraso'] ?? 0) as int,
    titulo: (json['titulo'] ?? '') as String,
    autor: (json['autor'] ?? '') as String,
    clienteNome: (json['cliente_nome'] ?? '') as String,
    temFila: (json['tem_fila'] ?? false) as bool,
    capaUrl: json['capa_url'] as String?,
  );
}

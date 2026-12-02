import 'datas.dart';

enum StatusExemplar {
  disponivel('disponível'),
  emprestado('emprestado'),
  indisponivel('indisponível');

  const StatusExemplar(this.valorApi);
  final String valorApi;

  static StatusExemplar daApi(String valor) => values.firstWhere(
    (s) => s.valorApi == valor,
    orElse: () => StatusExemplar.indisponivel,
  );
}

class EmprestimoAtual {
  const EmprestimoAtual({
    required this.emprestimoId,
    required this.clienteNome,
    required this.dataPrevista,
  });

  final int emprestimoId;
  final String clienteNome;
  final DateTime dataPrevista;

  factory EmprestimoAtual.fromJson(Map<String, dynamic> json) =>
      EmprestimoAtual(
        emprestimoId: json['emprestimo_id'] as int,
        clienteNome: json['cliente_nome'] as String,
        dataPrevista: lerData(json['data_prevista'] as String),
      );
}

class Exemplar {
  const Exemplar({
    required this.codigo,
    required this.isbn,
    required this.status,
    this.localizacao,
    this.emprestimoAtual,
    this.titulo,
    this.autor,
  });

  final String codigo;
  final String isbn;
  final StatusExemplar status;
  final String? localizacao;
  final EmprestimoAtual? emprestimoAtual;

  /// Preenchidos só na consulta por código (GET /exemplares/{codigo}).
  final String? titulo;
  final String? autor;

  bool get disponivel => status == StatusExemplar.disponivel;

  factory Exemplar.fromJson(Map<String, dynamic> json) => Exemplar(
    codigo: json['codigo'] as String,
    isbn: json['isbn'] as String,
    status: StatusExemplar.daApi(json['status'] as String),
    localizacao: json['localizacao'] as String?,
    emprestimoAtual: json['emprestimo_atual'] == null
        ? null
        : EmprestimoAtual.fromJson(
            json['emprestimo_atual'] as Map<String, dynamic>,
          ),
    titulo: json['titulo'] as String?,
    autor: json['autor'] as String?,
  );
}

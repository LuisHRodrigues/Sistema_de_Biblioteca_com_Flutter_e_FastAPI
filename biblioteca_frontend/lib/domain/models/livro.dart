class Livro {
  const Livro({
    required this.isbn,
    required this.isbnFormatado,
    required this.titulo,
    required this.autor,
    required this.editora,
    required this.ano,
    this.totalExemplares = 0,
    this.exemplaresDisponiveis = 0,
    this.reservasNaFila = 0,
    this.capaUrl,
  });

  final String isbn;
  final String isbnFormatado;
  final String titulo;
  final String autor;
  final String editora;
  final int ano;
  final int totalExemplares;
  final int exemplaresDisponiveis;
  final int reservasNaFila;

  /// Imagem da capa; null se não foi encontrada.
  final String? capaUrl;

  bool get disponivel => exemplaresDisponiveis > 0;

  factory Livro.fromJson(Map<String, dynamic> json) => Livro(
    isbn: json['isbn'] as String,
    isbnFormatado: (json['isbn_formatado'] ?? json['isbn']) as String,
    titulo: json['titulo'] as String,
    autor: json['autor'] as String,
    editora: json['editora'] as String,
    ano: json['ano'] as int,
    totalExemplares: (json['total_exemplares'] ?? 0) as int,
    exemplaresDisponiveis: (json['exemplares_disponiveis'] ?? 0) as int,
    reservasNaFila: (json['reservas_na_fila'] ?? 0) as int,
    capaUrl: json['capa_url'] as String?,
  );
}

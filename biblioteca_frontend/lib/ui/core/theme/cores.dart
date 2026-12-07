import 'package:material_ui/material_ui.dart';

/// Cores do app, tiradas do design.
abstract final class Cores {
  static const fundo = Color(0xFFF6F5F1);
  static const superficie = Color(0xFFFFFFFF);

  static const texto = Color(0xFF2F3437);
  static const textoSecundario = Color(0xFF65696C);
  static const textoTerciario = Color(0xFF8A8D8F);

  static const bordaCampo = Color(0xFF928E86);
  static const bordaCard = Color(0xFFE2DFD9);
  static const bordaChip = Color(0xFFDFDED8);
  static const linhaNavegacao = Color(0xFFDEDDD9);
  static const iconeInativo = Color(0xFF5E6266);
  static const divisor = Color(0xFFE9E6E0);

  static const badgeFundo = Color(0xFFEFECE5);
  static const avatarClaro = Color(0xFFE4DDD3);
  static const caixaFundo = Color(0xFFF4F2EE);

  // Pontinhos das etiquetas
  static const verde = Color(0xFF9CB8A6);
  static const vermelho = Color(0xFFC4898F);
  static const salmao = Color(0xFFC39A86);
  static const azul = Color(0xFF94A7B8);
  static const roxo = Color(0xFFA9A0C8);
  static const amarelo = Color(0xFFC8B06A);
  static const cinza = Color(0xFFB5B2AC);

  /// Texto e borda de erro
  static const vermelhoTexto = Color(0xFFB0545C);

  /// Cores das capas de livro, usadas em rodízio.
  static const capas = [
    Color(0xFFE9E5DC),
    Color(0xFFE7E0D6),
    Color(0xFFE4DDD3),
    Color(0xFFEBE7DE),
    Color(0xFFDED8CC),
  ];

  static Color capa(int indice) => capas[indice % capas.length];
}

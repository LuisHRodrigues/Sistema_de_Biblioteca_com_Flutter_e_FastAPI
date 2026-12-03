import 'package:material_ui/material_ui.dart';

import 'cores.dart';

ThemeData criarTema() {
  return ThemeData(
    useMaterial3: true,
    fontFamily: 'Inter',
    scaffoldBackgroundColor: Cores.fundo,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Cores.texto,
      primary: Cores.texto,
      surface: Cores.fundo,
    ),
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    textSelectionTheme: const TextSelectionThemeData(cursorColor: Cores.texto),
  );
}

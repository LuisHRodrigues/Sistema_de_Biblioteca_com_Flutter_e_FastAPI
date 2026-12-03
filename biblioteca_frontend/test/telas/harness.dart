import 'dart:convert';

import 'package:biblioteca_frontend/ui/core/theme/tema.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

bool _fontesCarregadas = false;

/// Carrega as fontes de verdade (Inter, ícones). Sem isso o teste desenha caixas no lugar das letras.
Future<void> carregarFontes() async {
  if (_fontesCarregadas) return;
  final manifesto =
      json.decode(await rootBundle.loadString('FontManifest.json')) as List;
  for (final familia in manifesto) {
    final loader = FontLoader(familia['family'] as String);
    for (final fonte in familia['fonts'] as List) {
      loader.addFont(rootBundle.load(fonte['asset'] as String));
    }
    await loader.load();
  }
  _fontesCarregadas = true;
}

/// Renderiza [tela] no tamanho do design (390x844 pt, 3x) e compara com test/telas/goldens/[nome].png.
Future<void> capturarTela(WidgetTester tester, Widget tela, String nome) async {
  await carregarFontes();
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: criarTema(),
      home: tela,
    ),
  );
  await tester.pumpAndSettle();
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$nome.png'),
  );
}

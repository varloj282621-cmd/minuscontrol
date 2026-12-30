// SPDX-FileCopyrightText: 2026 Carlos Vera / Grupo Associar
// SPDX-License-Identifier: GPL-3.0-or-later

import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:controle_agratto/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

double _contrast(Color a, Color b) {
  double channel(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  double luminance(Color c) =>
      0.2126 * channel(c.r) + 0.7152 * channel(c.g) + 0.0722 * channel(c.b);
  final la = luminance(a);
  final lb = luminance(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

Future<void> _loadRealFonts() async {
  final home = Platform.environment['HOME']!;
  final fonts =
      '$home/workspace/tools/minusplay-android/flutter/bin/cache/artifacts/material_fonts';
  Future<void> load(String family, List<String> files) async {
    final loader = FontLoader(family);
    for (final file in files) {
      final bytes = await File('$fonts/$file').readAsBytes();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
  }

  await load('Roboto', [
    'Roboto-Regular.ttf',
    'Roboto-Bold.ttf',
  ]);
  await load('MaterialIcons', ['MaterialIcons-Regular.otf']);
}

void main() {
  setUpAll(_loadRealFonts);

  testWidgets('tema claro vintage, logo e selos de marca em largura telefone', (
    tester,
  ) async {
    tester.view.physicalSize = const ui.Size(1170, 2532); // 390x844 @3x
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const ControleAgrattoApp());
    await tester.pump();

    final context = tester.element(find.byType(Scaffold));
    final theme = Theme.of(context);
    expect(theme.brightness, Brightness.light);
    expect(theme.scaffoldBackgroundColor.computeLuminance(), greaterThan(0.75));
    expect(theme.colorScheme.surface.computeLuminance(), greaterThan(0.85));
    expect(theme.colorScheme.onSurface.computeLuminance(), lessThan(0.08));
    expect(
      _contrast(theme.colorScheme.primary, theme.colorScheme.onPrimary),
      greaterThan(4.5),
    );
    expect(
      _contrast(theme.colorScheme.onSurface, theme.scaffoldBackgroundColor),
      greaterThan(7),
    );
    expect(find.byType(VintageLogo), findsWidgets);
    expect(find.byType(BrandBadge), findsWidgets);
    expect(find.text('MINUSCONTROL'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/minuscontrol-v2.2-controle.png'),
    );

    // Favoritos mantém contador/limite e área vazia no tema claro.
    await tester.tap(find.text('Favoritos').last);
    await tester.pump();
    expect(find.textContaining('0/10'), findsWidgets);
    expect(tester.takeException(), isNull);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/minuscontrol-v2.2-favoritos.png'),
    );

    // Busca mostra selos vintage originais por marca.
    await tester.tap(find.text('Buscar').last);
    await tester.pump();
    expect(find.byType(BrandBadge), findsWidgets);
    expect(find.textContaining('Elgin'), findsWidgets);
    expect(tester.takeException(), isNull);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/minuscontrol-v2.2-busca.png'),
    );
  });

  testWidgets('BrandBadge usa iniciais sem logotipo proprietário', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Row(
            children: [
              BrandBadge(brand: 'Elgin'),
              BrandBadge(brand: 'Agratto'),
              BrandBadge(brand: 'Midea Springer'),
            ],
          ),
        ),
      ),
    );
    expect(find.text('EL'), findsOneWidget);
    expect(find.text('AG'), findsOneWidget);
    expect(find.text('MS'), findsOneWidget);
  });
}

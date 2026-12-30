// SPDX-FileCopyrightText: 2026 Carlos Vera / Grupo Associar
// SPDX-License-Identifier: GPL-3.0-or-later

import 'package:controle_agratto/ir_protocols.dart';
import 'package:controle_agratto/main.dart';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('frames', () {
    test('gree: 8 bytes, power/modo/temp e checksum', () {
      final on = frameBytes(
          IrFamily.gree, const AcState(mode: AcMode.cool, temperature: 23));
      expect(on.length, 8);
      expect(on[0] & 0x08, 0x08); // power
      expect(on[0] & 0x07, 1); // frio
      expect(on[1] & 0x0F, 7); // 23-16
      final off = frameBytes(IrFamily.gree, const AcState(power: false));
      expect(off[0] & 0x08, 0);
      // checksum muda com a temperatura
      final warmer = frameBytes(
          IrFamily.gree, const AcState(mode: AcMode.cool, temperature: 24));
      expect(warmer[7], isNot(on[7]));
    });

    test('midea: frame 48 bits + invertido', () {
      final bytes = frameBytes(IrFamily.midea, const AcState());
      expect(bytes.length, 6);
      expect(bytes[0], 0xA1); // cabeçalho da família
      expect(bytes[1] & 0x80, 0x80); // power
      final pattern = buildPattern(IrFamily.midea, const AcState());
      expect(pattern.length, 2 * (2 + 48 * 2 + 2));
      expect(pattern.first, 4480);
    });

    test('coolix: código de 24 bits e desligar', () {
      final bytes = frameBytes(IrFamily.coolix, const AcState());
      expect(bytes.length, 3);
      expect(bytes[0], 0xB2);
      final off = frameBytes(IrFamily.coolix, const AcState(power: false));
      expect(off, [0xB2, 0x7B, 0xE0]);
    });

    test('padrões começam com cabeçalho e têm durações positivas', () {
      for (final family in IrFamily.values) {
        final pattern = buildPattern(family, const AcState());
        expect(pattern.length.isEven, isTrue, reason: '$family');
        expect(pattern.every((d) => d > 0), isTrue, reason: '$family');
        expect(pattern.first, greaterThan(400), reason: '$family');
      }
    });

    test('temperatura limitada a 16–30', () {
      expect(const AcState().copyWith(temperature: 10).temperature, 16);
      expect(const AcState().copyWith(temperature: 99).temperature, 30);
    });

    test('estados diferentes geram frames diferentes', () {
      for (final family in IrFamily.values) {
        final a = frameBytes(family, const AcState(temperature: 22));
        final b = frameBytes(family, const AcState(temperature: 23));
        expect(a, isNot(b), reason: '$family');
      }
    });
  });

  testWidgets('interface do controle aparece', (tester) async {
    tester.view.physicalSize = const ui.Size(1080, 3600);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ControleAgrattoApp());
    await tester.pump();
    expect(find.text('MinusControl'), findsOneWidget);
    expect(find.text('23°C'), findsOneWidget);
    expect(find.text('Control'), findsWidgets);
  });
}

// SPDX-FileCopyrightText: 2026 Carlos Vera / Grupo Associar
// SPDX-License-Identifier: GPL-3.0-or-later

import 'package:controle_agratto/catalog.dart';
import 'package:controle_agratto/ir_protocols.dart';
import 'package:controle_agratto/profiles.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('busca no catálogo', () {
    test('elgin eco inverter encontra Elgin primeiro', () {
      final results = searchCatalog('elgin eco inverter');
      expect(results, isNotEmpty);
      expect(results.first.brand, 'Elgin');
    });

    test('ELGINHWFI sem espaços encontra Elgin', () {
      final results = searchCatalog('ELGINHWFI');
      expect(results.any((e) => e.brand == 'Elgin'), isTrue);
    });

    test('midea springer encontra Midea/Springer', () {
      final results = searchCatalog('midea springer');
      expect(
        results.any((e) => e.brand == 'Midea' || e.brand == 'Springer'),
        isTrue,
      );
    });

    test('acentos são ignorados (britania)', () {
      expect(searchCatalog('britania').first.brand, 'Britânia');
    });

    test('Elgin atual testa Electra antes de Midea/ZH', () {
      final elgin = searchCatalog('elgin eco inverter').first;
      expect(elgin.candidates.first, IrFamily.electra);
    });
  });

  group('protocolos', () {
    test('todas as famílias geram padrão par marca/espaço', () {
      for (final family in IrFamily.values) {
        final pattern = buildPattern(family, const AcState());
        expect(pattern.length.isEven, isTrue, reason: family.name);
        expect(pattern.every((v) => v > 0), isTrue, reason: family.name);
      }
    });

    test('Electra checksum é soma dos 12 primeiros bytes', () {
      final b = frameBytes(IrFamily.electra, const AcState());
      expect(b.length, 13);
      expect(b[12], b.sublist(0, 12).fold(0, (a, x) => (a + x) & 0xFF));
      expect(b[0], 0xC3);
    });

    test('ZH/LT-01 pares são complementos', () {
      final b = frameBytes(IrFamily.zhlt01, const AcState());
      for (var i = 0; i < 12; i += 2) {
        expect(b[i], b[i + 1] ^ 0xFF);
      }
      expect(b[11], 0xD5);
    });

    test('Gree checksum de nibbles', () {
      final b = frameBytes(IrFamily.gree, const AcState(temperature: 25));
      var sum = 10;
      for (var i = 0; i < 4; i++) {
        sum += b[i] & 0x0F;
      }
      for (var i = 4; i < 7; i++) {
        sum += (b[i] >> 4) & 0x0F;
      }
      expect((b[7] >> 4) & 0x0F, sum & 0x0F);
    });

    test('Midea modo auto=2 e temp-17', () {
      final b = frameBytes(
          IrFamily.midea, const AcState(mode: AcMode.auto, temperature: 23));
      expect(b[1] & 0x07, 2);
      expect(b[2], 6);
    });

    test('Coolix desligado usa código fixo', () {
      expect(frameBytes(IrFamily.coolix, const AcState(power: false)),
          [0xB2, 0x7B, 0xE0]);
    });

    test('LG desligado usa código fixo 0x88C0051', () {
      final pattern = buildPattern(IrFamily.lg, const AcState(power: false));
      expect(pattern.first, 8500);
      expect(pattern.length, 2 + 28 * 2 + 2);
    });

    test('Panasonic portadora 36,7 kHz', () {
      expect(IrFamily.panasonic.carrierHz, 36700);
      expect(IrFamily.electra.carrierHz, 38000);
    });
  });

  group('assistente e perfis', () {
    test('wizard: não responde avança, responde guarda vencedor', () {
      final session = WizardSession(
          [IrFamily.electra, IrFamily.midea, IrFamily.zhlt01]);
      expect(session.current, IrFamily.electra);
      session.answer(false);
      expect(session.current, IrFamily.midea);
      session.answer(true);
      expect(session.winner, IrFamily.midea);
      expect(session.finished, isTrue);
    });

    test('wizard voltar e pular', () {
      final session = WizardSession([IrFamily.gree, IrFamily.midea]);
      session.skip();
      expect(session.current, IrFamily.midea);
      session.back();
      expect(session.current, IrFamily.gree);
    });

    test('perfil guardar -> exportar -> importar -> editar', () {
      const profile = AcProfile(
        id: 'p1',
        name: 'Cliente X — Sala',
        brand: 'Elgin',
        model: 'HWFI12',
        family: IrFamily.electra,
        state: const AcState(temperature: 22),
        history: const [],
      );
      final json = encodeProfiles([profile]);
      final restored = decodeProfiles(json).single;
      expect(restored.name, profile.name);
      expect(restored.family, IrFamily.electra);
      expect(restored.state.temperature, 22);
      final edited = restored.copyWith(name: 'Cliente X — Quarto');
      expect(edited.name, 'Cliente X — Quarto');
      expect(edited.id, restored.id);
    });
  });
}

// SPDX-FileCopyrightText: 2026 Carlos Vera / Grupo Associar
// SPDX-License-Identifier: GPL-3.0-or-later

import 'dart:convert';

import 'package:controle_agratto/ir_protocols.dart';
import 'package:controle_agratto/main.dart';
import 'package:controle_agratto/profiles.dart';
import 'package:flutter_test/flutter_test.dart';

AcProfile prof(String id, {bool favorite = false, int order = noFavoriteOrder}) =>
    AcProfile(
      id: id,
      name: 'Cliente $id',
      brand: 'Elgin',
      model: 'HWFI$id',
      family: IrFamily.electra,
      state: const AcState(temperature: 23),
      favorite: favorite,
      favoriteOrder: order,
    );

void main() {
  group('favoritos (máx. 10)', () {
    test('agregar 10 favoritos y contador', () {
      var profiles = [for (var i = 0; i < 12; i++) prof('$i')];
      for (var i = 0; i < 10; i++) {
        final (next, result) = addFavorite(profiles, '$i');
        expect(result, FavoriteAddResult.added);
        profiles = next;
      }
      expect(favoritesOf(profiles).length, 10);
      expect(favoritesOf(profiles).map((p) => p.id),
          [for (var i = 0; i < 10; i++) '$i']);
    });

    test('el 11º se bloquea sin borrar nada', () {
      var profiles = [for (var i = 0; i < 11; i++) prof('$i')];
      for (var i = 0; i < 10; i++) {
        profiles = addFavorite(profiles, '$i').$1;
      }
      final (next, result) = addFavorite(profiles, '10');
      expect(result, FavoriteAddResult.full);
      expect(favoritesOf(next).length, 10);
      expect(next.length, 11);
      expect(next.firstWhere((p) => p.id == '10').favorite, isFalse);
    });

    test('reemplazar uno existente conserva su perfil', () {
      var profiles = [for (var i = 0; i < 11; i++) prof('$i')];
      for (var i = 0; i < 10; i++) {
        profiles = addFavorite(profiles, '$i').$1;
      }
      final (next, result) =
          addFavorite(profiles, '10', replaceId: '3');
      expect(result, FavoriteAddResult.replaced);
      expect(favoritesOf(next).length, 10);
      expect(favoritesOf(next).last.id, '10');
      final replaced = next.firstWhere((p) => p.id == '3');
      expect(replaced.favorite, isFalse);
      expect(replaced.name, 'Cliente 3'); // perfil sigue guardado
    });

    test('editar nombre, quitar y reordenar', () {
      var profiles = [prof('a'), prof('b'), prof('c')];
      profiles = addFavorite(profiles, 'a').$1;
      profiles = addFavorite(profiles, 'b').$1;
      profiles = addFavorite(profiles, 'c').$1;
      profiles = moveFavorite(profiles, 'c', -1);
      expect(favoritesOf(profiles).map((p) => p.id), ['a', 'c', 'b']);
      profiles = [
        for (final p in profiles)
          p.id == 'c' ? p.copyWith(name: 'DaVita — Sala 3') : p,
      ];
      profiles = removeFavorite(profiles, 'a');
      expect(favoritesOf(profiles).map((p) => p.id), ['c', 'b']);
      expect(profiles.length, 3);
      expect(profiles.firstWhere((p) => p.id == 'c').name, 'DaVita — Sala 3');
    });

    test('persistencia: guardar, reabrir, editar y reabrir', () {
      var profiles = [prof('a'), prof('b')];
      profiles = addFavorite(profiles, 'b').$1;
      profiles = addFavorite(profiles, 'a').$1;
      final restored = decodeProfiles(encodeProfiles(profiles));
      expect(favoritesOf(restored).map((p) => p.id), ['b', 'a']);
      final edited = [
        for (final p in restored)
          p.id == 'b' ? p.copyWith(name: 'Editado — Sala') : p,
      ];
      final reopened = decodeProfiles(encodeProfiles(edited));
      expect(reopened.firstWhere((p) => p.id == 'b').name, 'Editado — Sala');
      expect(favoritesOf(reopened).length, 2);
    });

    test('migración v2 sin favoriteOrder no pierde perfiles', () {
      final v2 = jsonEncode({
        'app': 'MinusControl',
        'version': 2,
        'profiles': [
          for (var i = 0; i < 12; i++)
            {
              'id': '$i',
              'name': 'Viejo $i',
              'brand': 'Agratto',
              'model': 'Neo $i',
              'family': 'electra',
              'favorite': true,
              'state': const AcState().toJson(),
              'history': [],
            },
        ],
      });
      final migrated = decodeProfiles(v2);
      expect(migrated.length, 12); // ningún perfil se pierde
      expect(favoritesOf(migrated).length, maxFavorites);
      expect(favoritesOf(migrated).first.id, '0');
    });
  });

  testWidgets('área de Favoritos visible con contador y estado vacío',
      (tester) async {
    await tester.pumpWidget(const ControleAgrattoApp());
    await tester.pump();
    expect(find.text('Favoritos'), findsWidgets);
    await tester.tap(find.text('Favoritos').last);
    await tester.pump();
    expect(find.textContaining('0/10'), findsWidgets);
    // Estado vacío útil en ES o PT según locale de la prueba.
    expect(
      find.textContaining('favoritos').evaluate().isNotEmpty ||
          find.textContaining('Favoritos').evaluate().isNotEmpty,
      isTrue,
    );
  });
}

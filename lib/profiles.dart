// SPDX-FileCopyrightText: 2026 Carlos Vera / Grupo Associar
// SPDX-License-Identifier: GPL-3.0-or-later

/// Perfiles guardados (cliente/sala), historial de pruebas y lógica pura
/// del asistente de compatibilidad. Sin dependencias de Flutter para
/// poder probarlo con tests unitarios.
library;

import 'dart:convert';

import 'ir_protocols.dart';

class TestRecord {
  const TestRecord({
    required this.family,
    required this.responded,
    required this.atIso,
  });

  final IrFamily family;
  final bool responded;
  final String atIso;

  Map<String, Object?> toJson() => {
        'family': family.name,
        'responded': responded,
        'at': atIso,
      };

  static TestRecord? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final family = IrFamily.values
        .where((f) => f.name == raw['family'])
        .firstOrNull;
    if (family == null) return null;
    return TestRecord(
      family: family,
      responded: raw['responded'] == true,
      atIso: '${raw['at'] ?? ''}',
    );
  }
}

class AcProfile {
  const AcProfile({
    required this.id,
    required this.name,
    required this.brand,
    required this.model,
    required this.family,
    required this.state,
    this.favorite = false,
    this.favoriteOrder = noFavoriteOrder,
    this.history = const [],
  });

  final String id;

  /// Cliente / sala, ej. "DaVita Cajuru — Sala 3".
  final String name;
  final String brand;
  final String model;
  final IrFamily family;
  final AcState state;
  final bool favorite;

  /// Posição na área de Favoritos (0..9). [noFavoriteOrder] se não for favorito.
  final int favoriteOrder;
  final List<TestRecord> history;

  AcProfile copyWith({
    String? name,
    String? brand,
    String? model,
    IrFamily? family,
    AcState? state,
    bool? favorite,
    int? favoriteOrder,
    List<TestRecord>? history,
  }) {
    return AcProfile(
      id: id,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      family: family ?? this.family,
      state: state ?? this.state,
      favorite: favorite ?? this.favorite,
      favoriteOrder: favoriteOrder ?? this.favoriteOrder,
      history: history ?? this.history,
    );
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'name': name,
        'brand': brand,
        'model': model,
        'family': family.name,
        'favorite': favorite,
        'favoriteOrder': favoriteOrder,
        'state': state.toJson(),
        'history': history.map((h) => h.toJson()).toList(),
      };

  static AcProfile? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final family = IrFamily.values
        .where((f) => f.name == raw['family'])
        .firstOrNull;
    if (family == null) return null;
    return AcProfile(
      id: '${raw['id'] ?? ''}',
      name: '${raw['name'] ?? ''}',
      brand: '${raw['brand'] ?? ''}',
      model: '${raw['model'] ?? ''}',
      family: family,
      favorite: raw['favorite'] == true,
      favoriteOrder: raw['favoriteOrder'] is num
          ? (raw['favoriteOrder'] as num).toInt()
          : noFavoriteOrder,
      state: AcState.fromJson(Map<String, Object?>.from(raw['state'] as Map? ?? const {})),
      history: [
        for (final h in (raw['history'] as List? ?? const []))
          if (TestRecord.fromJson(h) case final record?) record,
      ],
    );
  }
}

/// Limite da área de Favoritos pedido por Carlos.
const int maxFavorites = 10;
const int noFavoriteOrder = 1 << 30;

enum FavoriteAddResult { added, alreadyFavorite, full, replaced, notFound }

/// Favoritos ordenados como aparecem na área de Favoritos.
List<AcProfile> favoritesOf(List<AcProfile> profiles) {
  final indexed = <(int, AcProfile)>[
    for (var i = 0; i < profiles.length; i++)
      if (profiles[i].favorite) (i, profiles[i]),
  ]..sort((a, b) {
      final byOrder = a.$2.favoriteOrder.compareTo(b.$2.favoriteOrder);
      return byOrder != 0 ? byOrder : a.$1.compareTo(b.$1);
    });
  return [for (final e in indexed) e.$2];
}

/// Normaliza ordens 0..9 e aplica o limite de [maxFavorites] sem apagar
/// perfis: favoritos excedentes (ex.: migração/importação) só perdem a
/// estrela. A ordem da lista de perfis é preservada.
List<AcProfile> normalizeFavorites(List<AcProfile> profiles) {
  final favIds = favoritesOf(profiles).take(maxFavorites).map((p) => p.id).toList();
  return [
    for (final p in profiles)
      if (favIds.contains(p.id))
        p.copyWith(favorite: true, favoriteOrder: favIds.indexOf(p.id))
      else
        p.copyWith(favorite: false, favoriteOrder: noFavoriteOrder),
  ];
}

/// Adiciona [id] aos favoritos. Se já houver [maxFavorites], devolve
/// [FavoriteAddResult.full] sem alterar nada, salvo se [replaceId] indicar
/// qual favorito existente sai (o perfil dele continua guardado).
(List<AcProfile>, FavoriteAddResult) addFavorite(
  List<AcProfile> profiles,
  String id, {
  String? replaceId,
}) {
  final normalized = normalizeFavorites(profiles);
  final target = normalized.where((p) => p.id == id).firstOrNull;
  if (target == null) return (normalized, FavoriteAddResult.notFound);
  if (target.favorite) return (normalized, FavoriteAddResult.alreadyFavorite);
  final favs = favoritesOf(normalized);
  if (favs.length >= maxFavorites) {
    if (replaceId == null || !favs.any((p) => p.id == replaceId)) {
      return (normalized, FavoriteAddResult.full);
    }
    final without = [
      for (final p in normalized)
        p.id == replaceId
            ? p.copyWith(favorite: false, favoriteOrder: noFavoriteOrder)
            : p,
    ];
    final added = [
      for (final p in without)
        p.id == id
            ? p.copyWith(favorite: true, favoriteOrder: maxFavorites - 1)
            : p,
    ];
    return (normalizeFavorites(added), FavoriteAddResult.replaced);
  }
  final added = [
    for (final p in normalized)
      p.id == id ? p.copyWith(favorite: true, favoriteOrder: favs.length) : p,
  ];
  return (normalizeFavorites(added), FavoriteAddResult.added);
}

/// Tira a estrela; o perfil continua guardado em Perfis.
List<AcProfile> removeFavorite(List<AcProfile> profiles, String id) =>
    normalizeFavorites([
      for (final p in profiles)
        p.id == id
            ? p.copyWith(favorite: false, favoriteOrder: noFavoriteOrder)
            : p,
    ]);

/// Move um favorito uma posição para cima (-1) ou para baixo (+1).
List<AcProfile> moveFavorite(List<AcProfile> profiles, String id, int delta) {
  final favs = favoritesOf(normalizeFavorites(profiles));
  final i = favs.indexWhere((p) => p.id == id);
  final j = i + delta;
  if (i < 0 || j < 0 || j >= favs.length) return normalizeFavorites(profiles);
  final reordered = [...favs];
  final moved = reordered.removeAt(i);
  reordered.insert(j, moved);
  final orderById = {for (var k = 0; k < reordered.length; k++) reordered[k].id: k};
  return normalizeFavorites([
    for (final p in profiles)
      orderById.containsKey(p.id)
          ? p.copyWith(favorite: true, favoriteOrder: orderById[p.id])
          : p,
  ]);
}

String encodeProfiles(List<AcProfile> profiles) =>
    jsonEncode({'app': 'MinusControl', 'version': 3, 'profiles': [
      for (final p in profiles) p.toJson(),
    ]});

List<AcProfile> decodeProfiles(String? raw) {
  if (raw == null || raw.trim().isEmpty) return const [];
  try {
    final decoded = jsonDecode(raw);
    final list = decoded is Map ? decoded['profiles'] : decoded;
    if (list is! List) return const [];
    // Migração v2 -> v3: perfis antigos sem favoriteOrder ganham ordem
    // pela posição na lista; nenhum perfil é apagado.
    return normalizeFavorites([
      for (final item in list)
        if (AcProfile.fromJson(item) case final profile?) profile,
    ]);
  } catch (_) {
    return const [];
  }
}

/// Asistente: candidatos ordenados, probar uno por uno hasta que responda.
class WizardSession {
  WizardSession(List<IrFamily> candidates)
      : candidates = List.unmodifiable(_dedupe(candidates));

  static List<IrFamily> _dedupe(List<IrFamily> input) {
    final seen = <IrFamily>{};
    return [for (final f in input) if (seen.add(f)) f];
  }

  final List<IrFamily> candidates;
  int index = 0;
  final Map<IrFamily, bool> results = {};

  IrFamily? get current =>
      index >= 0 && index < candidates.length ? candidates[index] : null;

  bool get finished => winner != null || index >= candidates.length;

  IrFamily? get winner {
    for (final entry in results.entries) {
      if (entry.value) return entry.key;
    }
    return null;
  }

  /// Registra respuesta y avanza. Devuelve el siguiente candidato o null.
  IrFamily? answer(bool responded) {
    final family = current;
    if (family == null) return null;
    results[family] = responded;
    index++;
    return current;
  }

  /// Salta el candidato actual sin registrar resultado.
  IrFamily? skip() {
    if (current == null) return null;
    index++;
    return current;
  }

  /// Vuelve al candidato anterior para re-probar.
  IrFamily? back() {
    if (index <= 0) return current;
    index--;
    return current;
  }

  void restart() {
    index = 0;
    results.clear();
  }
}

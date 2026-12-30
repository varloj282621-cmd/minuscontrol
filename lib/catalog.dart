// SPDX-FileCopyrightText: 2026 Carlos Vera / Grupo Associar
// SPDX-License-Identifier: GPL-3.0-or-later


/// Catálogo offline de marcas/linhas vendidas no Brasil e famílias IR
/// candidatas, em ordem de teste. A cobertura é por família de
/// protocolo, não por modelo: `confidence` diz o quanto a fonte aberta
/// sustenta o mapeamento. Nada aqui garante resposta num aparelho real.
library;

import 'ir_protocols.dart';

enum Confidence { confirmed, likely, unknown }

class CatalogEntry {
  const CatalogEntry({
    required this.brand,
    required this.line,
    required this.models,
    required this.candidates,
    required this.confidence,
    this.note = '',
  });

  final String brand;
  final String line;
  final List<String> models;
  final List<IrFamily> candidates;
  final Confidence confidence;
  final String note;
}

const catalog = <CatalogEntry>[
  // ------------------------------------------------------------- Elgin
  CatalogEntry(
    brand: 'Elgin',
    line: 'Eco Inverter / Eco Power / Eco Plus (controle YKR)',
    models: [
      'HWFI', 'HVFI', 'HEFI', 'HWQI', 'HVQI', 'HEQI', 'HPFI', 'HPQI',
      'Eco Inverter', 'Eco Power', 'Eco Plus', 'YKR-H/002E', 'YKR-K/001E',
    ],
    candidates: [IrFamily.electra, IrFamily.midea, IrFamily.zhlt01],
    confidence: Confidence.likely,
    note: 'Controle YKR = família Electra/AUX. ZH/LT-01 só se estiver '
        'marcado no controle.',
  ),
  CatalogEntry(
    brand: 'Elgin',
    line: 'Eco Inverter II / III',
    models: [
      'HJFI', 'HJQI', 'HJFC', 'HJQC', 'HVFE', 'Eco Inverter II',
      'Eco Inverter III', 'Eco Inverter Pro',
    ],
    candidates: [IrFamily.electra, IrFamily.midea, IrFamily.zhlt01],
    confidence: Confidence.likely,
    note: 'Mesma geração de controle YKR das linhas Eco.',
  ),
  CatalogEntry(
    brand: 'Elgin',
    line: 'Eco Dream / Eco Star / K7',
    models: ['HIFI', 'HIFE', 'HIFI24C2WA', 'Eco Dream', 'Eco Star', 'K7 Plus'],
    candidates: [IrFamily.electra, IrFamily.midea, IrFamily.zhlt01],
    confidence: Confidence.unknown,
    note: 'HIFI24C2WA sem família confirmada em fonte aberta.',
  ),
  CatalogEntry(
    brand: 'Elgin',
    line: 'Hi Wall / Cassete / Piso-Teto',
    models: [
      'HLFI', 'KPFI', 'KPQI', 'KVQI', 'KOQE', 'PVQI', 'PDFI',
      'Cassete', 'Piso Teto', 'Hi Wall',
    ],
    candidates: [IrFamily.electra, IrFamily.midea, IrFamily.zhlt01],
    confidence: Confidence.likely,
  ),
  CatalogEntry(
    brand: 'Elgin',
    line: 'Geração antiga (HVQI..B2FB) / Janela',
    models: ['HVQI12B2FB', 'B2FB', 'Janela', 'ZH/LT-01'],
    candidates: [IrFamily.midea, IrFamily.zhlt01, IrFamily.electra],
    confidence: Confidence.confirmed,
    note: 'HVQI12B2FB decodificado de codebook SmartIR = Midea 48 bits.',
  ),
  // ----------------------------------------------------------- Agratto
  CatalogEntry(
    brand: 'Agratto',
    line: 'Neo Inverter / New',
    models: ['ICS', 'ICST', 'Neo Inverter', 'YKR-K', 'YKR-H'],
    candidates: [IrFamily.electra, IrFamily.zhlt01, IrFamily.midea],
    confidence: Confidence.likely,
    note: 'Controle YKR compartilhado com Elgin.',
  ),
  CatalogEntry(
    brand: 'Agratto',
    line: 'Bio / Fit / One',
    models: ['DCS', 'DCST', 'CCS', 'FICST', 'ACS', 'ACST', 'Bio', 'Fit', 'One'],
    candidates: [IrFamily.electra, IrFamily.midea, IrFamily.coolix],
    confidence: Confidence.likely,
  ),
  CatalogEntry(
    brand: 'Agratto',
    line: 'Liv / Zen / Eco / Cassete / Piso-Teto',
    models: [
      'LCS', 'LCST', 'ZICST', 'ECS', 'LCI', 'LPTI',
      'Liv', 'Zen', 'Cassete', 'Piso Teto',
    ],
    candidates: [IrFamily.electra, IrFamily.midea, IrFamily.zhlt01],
    confidence: Confidence.unknown,
    note: 'Linhas novas sem confirmação aberta.',
  ),
  // ---------------------------------------------- Midea/Springer/Carrier
  CatalogEntry(
    brand: 'Midea',
    line: 'AirVolution / Xtreme Save / Inverter Quattro',
    models: [
      '42EFVC', '42AGVC', '42EZVC', 'AirVolution', 'Xtreme Save',
      'Inverter Quattro', 'RG57', 'RG10', 'RG51',
    ],
    candidates: [IrFamily.midea, IrFamily.coolix],
    confidence: Confidence.confirmed,
    note: 'RG57 tende Coolix, RG51 tende Midea: testar os dois.',
  ),
  CatalogEntry(
    brand: 'Springer',
    line: 'Springer Midea / Carrier',
    models: ['Springer', '42FNCA', 'AirVolution', 'RG57', 'RG10'],
    candidates: [IrFamily.midea, IrFamily.coolix],
    confidence: Confidence.confirmed,
  ),
  CatalogEntry(
    brand: 'Carrier',
    line: 'XPower / Xperience / Cassete',
    models: ['42ZQVF', '42ZQB', 'XPower', 'Xperience', 'Cassete'],
    candidates: [IrFamily.midea, IrFamily.coolix, IrFamily.carrier64],
    confidence: Confidence.likely,
    note: 'Hi-wall BR tende Midea Carrier; carrier64 é a clássica.',
  ),
  CatalogEntry(
    brand: 'Komeco',
    line: 'Maxime / Hi Wall',
    models: ['KOS09FC', 'Maxime', 'R06', 'ZH/JT-03', 'ZH/KZ-01'],
    candidates: [IrFamily.midea, IrFamily.coolix, IrFamily.zhlt01],
    confidence: Confidence.likely,
  ),
  // -------------------------------------------------------- LG/Samsung
  CatalogEntry(
    brand: 'LG',
    line: 'Dual Inverter / Artcool / Dual Voice',
    models: [
      'S3-Q', 'S3-W', 'Dual Inverter', 'Artcool', 'Dual Voice',
      'Uniq', 'LP1419IVSI',
    ],
    candidates: [IrFamily.lg],
    confidence: Confidence.confirmed,
  ),
  CatalogEntry(
    brand: 'Samsung',
    line: 'WindFree / Digital Inverter',
    models: [
      'AR09', 'AR12', 'AR18', 'WindFree', 'F-AR60',
      'Digital Inverter Ultra', 'AR09DYFZ',
    ],
    candidates: [IrFamily.samsung],
    confidence: Confidence.confirmed,
  ),
  // ------------------------------------------- Daikin/Fujitsu/Panasonic
  CatalogEntry(
    brand: 'Daikin',
    line: 'EcoSwing / Advance / Full Inverter',
    models: ['FTKP', 'FTKC', 'FTHC', 'FTK', 'EcoSwing', 'Advance'],
    candidates: [IrFamily.daikin],
    confidence: Confidence.confirmed,
    note: 'Variante ARC do modelo BR não confirmada.',
  ),
  CatalogEntry(
    brand: 'Fujitsu',
    line: 'Airstage Premium / Essencial',
    models: ['ASBG', 'ASKA', 'Airstage', 'Nocria', 'Premium Inverter'],
    candidates: [IrFamily.fujitsu],
    confidence: Confidence.confirmed,
  ),
  CatalogEntry(
    brand: 'Panasonic',
    line: 'Econavi / Linha S / Linha RE',
    models: ['CS-PS', 'CS-S', 'CS-RE', 'Econavi'],
    candidates: [IrFamily.panasonic],
    confidence: Confidence.confirmed,
  ),
  CatalogEntry(
    brand: 'Toshiba',
    line: 'RAS / Daiseikai',
    models: ['RAS', 'Daiseikai'],
    candidates: [IrFamily.toshiba, IrFamily.carrier64],
    confidence: Confidence.likely,
  ),
  CatalogEntry(
    brand: 'Mitsubishi',
    line: 'Electric MSZ / Heavy SRK',
    models: ['MSZ', 'MSC-GA', 'SRK', 'FDTC'],
    candidates: [IrFamily.mitsubishi],
    confidence: Confidence.confirmed,
    note: 'Variantes 88/112/136/152 existem; esta é a 18 bytes.',
  ),
  CatalogEntry(
    brand: 'Hitachi',
    line: 'AirHome 600 / Aircore 600',
    models: ['SPK09', 'SPK12', 'SPK24', 'SPC36', 'AirHome', 'Aircore'],
    candidates: [IrFamily.hitachi344, IrFamily.whirlpool],
    confidence: Confidence.likely,
  ),
  // ------------------------------------------------- Gree/TCL/Electrolux
  CatalogEntry(
    brand: 'Gree',
    line: 'G-Top / Eco Garden / G-Diamond',
    models: ['GWC', 'G-Top', 'Eco Garden', 'G-Diamond', 'G-Classic', 'G-Side'],
    candidates: [IrFamily.gree, IrFamily.kelvinator],
    confidence: Confidence.confirmed,
    note: 'Kelvinator só com controle YAP0F/YAPOF3.',
  ),
  CatalogEntry(
    brand: 'TCL',
    line: 'T-Pro / Elite / BreezeIN',
    models: ['T-Pro', 'Elite', 'TAC-12CSGV', 'BreezeIN', 'TAC'],
    candidates: [IrFamily.tcl112],
    confidence: Confidence.confirmed,
  ),
  CatalogEntry(
    brand: 'Electrolux',
    line: 'Color Adapt / Ecoturbo / MaxComfort',
    models: ['Color Adapt', 'Ecoturbo', 'MaxComfort', 'SP12F', 'JI', 'YI'],
    candidates: [IrFamily.tcl112, IrFamily.electra],
    confidence: Confidence.likely,
  ),
  CatalogEntry(
    brand: 'Consul',
    line: 'Bem Estar / Facilite / Triple Inverter',
    models: ['Bem Estar', 'Facilite', 'CBK09DBXCJ', 'CCS07FB', 'DG11J1'],
    candidates: [IrFamily.whirlpool, IrFamily.kelon],
    confidence: Confidence.likely,
    note: 'Consul é Whirlpool; sem codebook BR confirmado.',
  ),
  CatalogEntry(
    brand: 'Hisense',
    line: 'Connect / Hi-Efficiency / Eco Plus II',
    models: ['AS-12TW2RLD', 'AS-09TW', 'AS-30TW', 'DG11L1', 'DG11J1'],
    candidates: [IrFamily.kelon, IrFamily.whirlpool],
    confidence: Confidence.likely,
  ),
  CatalogEntry(
    brand: 'York',
    line: 'Top Inverter / Hi Wall Inverter',
    models: ['YHHE09C3I', 'Top Inverter', 'ZH/JT-03'],
    candidates: [IrFamily.york, IrFamily.hitachi344, IrFamily.midea],
    confidence: Confidence.unknown,
  ),
  CatalogEntry(
    brand: 'Sharp',
    line: 'AY / AH Split Inverter',
    models: ['AY-ZP', 'AY-X09LCJ', 'AY', 'AH'],
    candidates: [IrFamily.sharp, IrFamily.kelvinator, IrFamily.gree],
    confidence: Confidence.likely,
  ),
  CatalogEntry(
    brand: 'Haier',
    line: 'HSU Inverter / Portátil',
    models: ['HSU', 'HMPF-12FC1NBP'],
    candidates: [IrFamily.haier],
    confidence: Confidence.likely,
  ),
  // ------------------------------------- Sem código confirmado (teste)
  CatalogEntry(
    brand: 'Philco',
    line: 'PAC / Eco Inverter',
    models: ['PAC9FC', 'PAC12FC', 'PAC18FC', 'PAC30000IQFM15', 'PH12000FM5'],
    candidates: [
      IrFamily.tcl112, IrFamily.midea, IrFamily.gree, IrFamily.electra,
    ],
    confidence: Confidence.unknown,
    note: 'Sem mapeamento BR confirmado: só ordem de teste.',
  ),
  CatalogEntry(
    brand: 'Britânia',
    line: 'Prime Air',
    models: ['Prime Air', '9FC', '12QC', '12QG', '12QTW', 'PRIME12F0'],
    candidates: [
      IrFamily.midea, IrFamily.gree, IrFamily.tcl112, IrFamily.electra,
    ],
    confidence: Confidence.unknown,
    note: 'Sem codebook aberto: só ordem de teste.',
  ),
  CatalogEntry(
    brand: 'HQ',
    line: 'VIHT Inverter / Portátil',
    models: ['VIHT09', 'VIHT12', 'VIHT18', 'VIHT24', 'VIHT12CO3S2S713'],
    candidates: [
      IrFamily.midea, IrFamily.gree, IrFamily.tcl112, IrFamily.electra,
    ],
    confidence: Confidence.unknown,
    note: 'Sem codebook aberto: só ordem de teste.',
  ),
  CatalogEntry(
    brand: 'Ventisol',
    line: 'Split Inverter / Portátil / Janela',
    models: ['Ventisol', 'Split Inverter', 'Portátil', 'Janela'],
    candidates: [IrFamily.midea, IrFamily.gree, IrFamily.tcl112],
    confidence: Confidence.unknown,
    note: 'Sem código verificável: só ordem de teste.',
  ),
];

/// Normaliza para busca: minúsculas, sem acentos, sem espaços/pontuação.
String normalizeSearch(String input) {
  const accents = {
    'á': 'a', 'à': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a',
    'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e',
    'í': 'i', 'ì': 'i', 'î': 'i', 'ï': 'i',
    'ó': 'o', 'ò': 'o', 'ô': 'o', 'õ': 'o', 'ö': 'o',
    'ú': 'u', 'ù': 'u', 'û': 'u', 'ü': 'u',
    'ç': 'c', 'ñ': 'n',
  };
  final lower = input.toLowerCase();
  final buffer = StringBuffer();
  for (final rune in lower.runes) {
    final char = String.fromCharCode(rune);
    final mapped = accents[char] ?? char;
    if (RegExp(r'[a-z0-9]').hasMatch(mapped)) buffer.write(mapped);
  }
  return buffer.toString();
}

List<CatalogEntry> searchCatalog(String query) {
  final q = normalizeSearch(query);
  if (q.isEmpty) return catalog;
  final scored = <(int, CatalogEntry)>[];
  for (final entry in catalog) {
    final haystacks = [
      normalizeSearch(entry.brand),
      normalizeSearch(entry.line),
      normalizeSearch('${entry.brand} ${entry.line}'),
      for (final model in entry.models) normalizeSearch(model),
      for (final model in entry.models)
        normalizeSearch('${entry.brand} $model'),
    ];
    var score = -1;
    for (final hay in haystacks) {
      if (hay == q) {
        score = 100;
        break;
      } else if (hay.startsWith(q)) {
        score = score < 80 ? 80 : score;
      } else if (hay.contains(q)) {
        score = score < 50 ? 50 : score;
      }
    }
    // Busca por palavras: "elgin eco inverter" casa marca+linha.
    if (score < 0) {
      final words = query
          .split(RegExp(r'\s+'))
          .map(normalizeSearch)
          .where((w) => w.isNotEmpty)
          .toList();
      final full = normalizeSearch(
          '${entry.brand} ${entry.line} ${entry.models.join(' ')}');
      if (words.length > 1 && words.every(full.contains)) score = 40;
    }
    if (score >= 0) scored.add((score, entry));
  }
  scored.sort((a, b) => b.$1.compareTo(a.$1));
  return [for (final s in scored) s.$2];
}

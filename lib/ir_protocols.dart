// SPDX-FileCopyrightText: 2026 Carlos Vera / Grupo Associar
// SPDX-License-Identifier: GPL-3.0-or-later


/// Famílias de protocolo IR de ar-condicionado implementadas a partir
/// das especificações públicas do projeto IRremoteESP8266
/// (https://github.com/crankyoldgit/IRremoteESP8266, licença LGPL-2.1)
/// e, para ZH/LT-01, da especificação pública do ESPHome/HeatpumpIR.
/// Nenhum código proprietário de Xiaomi/Elgin/Agratto foi copiado:
/// são reimplementações dos formatos de frame documentados.
///
/// A cobertura é por FAMÍLIA de protocolo, não por modelo: um aparelho
/// concreto pode ou não responder a uma família candidata. A app usa
/// o assistente de compatibilidade para descobrir qual responde.
library;

enum AcMode { auto, cool, dry, fan, heat }

enum FanSpeed { auto, low, medium, high }

enum IrFamily {
  electra('Electra / AUX (controle YKR)'),
  zhlt01('ZH/LT-01 (controle genérico)'),
  gree('Gree'),
  kelvinator('Kelvinator (YAP0F)'),
  midea('Midea / Springer'),
  coolix('Coolix (RG57)'),
  lg('LG'),
  samsung('Samsung'),
  daikin('Daikin ARC'),
  fujitsu('Fujitsu'),
  panasonic('Panasonic'),
  toshiba('Toshiba'),
  tcl112('TCL 112 / Electrolux'),
  york('York'),
  whirlpool('Whirlpool / Consul (DG11)'),
  carrier64('Carrier 64'),
  hitachi344('Hitachi 344'),
  mitsubishi('Mitsubishi'),
  haier('Haier'),
  sharp('Sharp'),
  kelon('Kelon / Hisense-AUX');

  const IrFamily(this.label);
  final String label;

  /// Frequência da portadora (Hz). Panasonic usa 36,7 kHz.
  int get carrierHz => this == IrFamily.panasonic ? 36700 : 38000;
}

class AcState {
  const AcState({
    this.power = true,
    this.mode = AcMode.cool,
    this.temperature = 23,
    this.fan = FanSpeed.auto,
    this.swing = false,
    this.turbo = false,
    this.sleep = false,
    this.display = true,
  });

  final bool power;
  final AcMode mode;

  /// 16–30 °C (cada família limita ao seu intervalo).
  final int temperature;
  final FanSpeed fan;
  final bool swing;
  final bool turbo;
  final bool sleep;
  final bool display;

  AcState copyWith({
    bool? power,
    AcMode? mode,
    int? temperature,
    FanSpeed? fan,
    bool? swing,
    bool? turbo,
    bool? sleep,
    bool? display,
  }) {
    return AcState(
      power: power ?? this.power,
      mode: mode ?? this.mode,
      temperature: (temperature ?? this.temperature).clamp(16, 30),
      fan: fan ?? this.fan,
      swing: swing ?? this.swing,
      turbo: turbo ?? this.turbo,
      sleep: sleep ?? this.sleep,
      display: display ?? this.display,
    );
  }

  Map<String, Object?> toJson() => {
        'power': power,
        'mode': mode.name,
        'temperature': temperature,
        'fan': fan.name,
        'swing': swing,
        'turbo': turbo,
        'sleep': sleep,
        'display': display,
      };

  factory AcState.fromJson(Map<String, Object?> json) {
    AcMode modeOf(Object? v) => AcMode.values.firstWhere(
          (m) => m.name == v,
          orElse: () => AcMode.cool,
        );
    FanSpeed fanOf(Object? v) => FanSpeed.values.firstWhere(
          (f) => f.name == v,
          orElse: () => FanSpeed.auto,
        );
    return AcState(
      power: json['power'] as bool? ?? true,
      mode: modeOf(json['mode']),
      temperature: (json['temperature'] as num?)?.toInt() ?? 23,
      fan: fanOf(json['fan']),
      swing: json['swing'] as bool? ?? false,
      turbo: json['turbo'] as bool? ?? false,
      sleep: json['sleep'] as bool? ?? false,
      display: json['display'] as bool? ?? true,
    );
  }
}

/// Padrão de pulsos (µs, alternando marca/espaço) para [family].
List<int> buildPattern(IrFamily family, AcState s) => switch (family) {
      IrFamily.electra => _frame(9166, 4470, _electra(s), 646, 1647, 547),
      IrFamily.zhlt01 => _frame(6100, 7400, _zhlt01(s), 500, 1800, 600),
      IrFamily.gree => _greePattern(s),
      IrFamily.kelvinator => _kelvinatorPattern(s),
      IrFamily.midea => _mideaPattern(s),
      IrFamily.coolix => _coolixPattern(s),
      IrFamily.lg => _lgPattern(s),
      IrFamily.samsung => _samsungPattern(s),
      IrFamily.daikin => _daikinPattern(s),
      IrFamily.fujitsu => _fujitsuPattern(s),
      IrFamily.panasonic => _panasonicPattern(s),
      IrFamily.toshiba => _toshibaPattern(s),
      IrFamily.tcl112 => _frame(3000, 1650, _tcl112(s), 500, 1050, 325),
      IrFamily.york => _frame(4887, 2267, _york(s), 612, 1778, 579),
      IrFamily.whirlpool => _whirlpoolPattern(s),
      IrFamily.carrier64 => _carrierPattern(s),
      IrFamily.hitachi344 => _frame(3300, 1700, _hitachi(s), 400, 1250, 500),
      IrFamily.mitsubishi =>
        _frame(3400, 1750, _mitsubishi(s), 450, 1300, 420, gap: 15500, repeat: 1),
      IrFamily.haier => _haierPattern(s),
      IrFamily.sharp => _frame(3800, 1900, _sharp(s), 470, 1400, 500),
      IrFamily.kelon => _frame(9000, 4600, _kelon(s), 560, 1680, 600,
          gap: 200000),
    };

/// Bytes do frame principal (testes/diagnóstico).
List<int> frameBytes(IrFamily family, AcState s) => switch (family) {
      IrFamily.electra => _electra(s),
      IrFamily.zhlt01 => _zhlt01(s),
      IrFamily.gree => _gree(s),
      IrFamily.kelvinator => _kelvinator(s),
      IrFamily.midea => _midea(s),
      IrFamily.coolix => _coolix(s),
      IrFamily.lg => _lgBytes(s),
      IrFamily.samsung => _samsung(s),
      IrFamily.daikin => _daikin(s),
      IrFamily.fujitsu => _fujitsu(s),
      IrFamily.panasonic => _panasonic(s),
      IrFamily.toshiba => _toshiba(s),
      IrFamily.tcl112 => _tcl112(s),
      IrFamily.york => _york(s),
      IrFamily.whirlpool => _whirlpool(s),
      IrFamily.carrier64 => _carrier(s),
      IrFamily.hitachi344 => _hitachi(s),
      IrFamily.mitsubishi => _mitsubishi(s),
      IrFamily.haier => _haier(s),
      IrFamily.sharp => _sharp(s),
      IrFamily.kelon => _kelon(s),
    };

// ------------------------------------------------------------- helpers
void _set(List<int> b, int byte, int shift, int width, int value) {
  final mask = ((1 << width) - 1) << shift;
  b[byte] = (b[byte] & ~mask) | ((value << shift) & mask);
}

int _sum(List<int> b, [int start = 0, int? end]) {
  var total = 0;
  for (var i = start; i < (end ?? b.length); i++) {
    total = (total + b[i]) & 0xFF;
  }
  return total;
}

List<int> _bits(List<int> bytes, int mark, int one, int zero,
    {bool msb = false}) {
  final out = <int>[];
  for (final byte in bytes) {
    for (var i = 0; i < 8; i++) {
      final bit = msb ? (byte >> (7 - i)) & 1 : (byte >> i) & 1;
      out.add(mark);
      out.add(bit == 1 ? one : zero);
    }
  }
  return out;
}

/// Frame genérico: cabeçalho + bytes + marca final + pausa.
List<int> _frame(int hdrMark, int hdrSpace, List<int> bytes, int mark,
    int one, int zero,
    {bool msb = false, int gap = 100000, int repeat = 0}) {
  final single = <int>[
    if (hdrMark > 0) ...[hdrMark, hdrSpace],
    ..._bits(bytes, mark, one, zero, msb: msb),
    mark,
    gap,
  ];
  return [for (var i = 0; i <= repeat; i++) ...single];
}

int _temp(AcState s, int min, int max) => s.temperature.clamp(min, max);

// ------------------------------------------------------------- Electra
// 13 B LSB. Controle YKR (AUX) usado por Elgin/Agratto atuais.
List<int> _electra(AcState s) {
  final b = List<int>.filled(13, 0);
  b[0] = 0xC3;
  b[11] = s.display ? 0x15 : 0x08;
  _set(b, 1, 0, 3, s.swing ? 0 : 7); // SwingV on=0 off=7
  _set(b, 1, 3, 5, _temp(s, 16, 32) - 8);
  _set(b, 2, 5, 3, s.swing ? 0 : 7); // SwingH
  _set(b, 4, 5, 3,
      const {FanSpeed.auto: 5, FanSpeed.low: 3, FanSpeed.medium: 2, FanSpeed.high: 1}[s.fan]!);
  _set(b, 5, 6, 1, s.turbo ? 1 : 0);
  _set(b, 6, 5, 3,
      const {AcMode.auto: 0, AcMode.cool: 1, AcMode.dry: 2, AcMode.heat: 4, AcMode.fan: 6}[s.mode]!);
  _set(b, 9, 5, 1, s.power ? 1 : 0);
  b[12] = _sum(b, 0, 12);
  return b;
}

// ------------------------------------------------------------ ZH/LT-01
// 12 B LSB: bytes ímpares de dados, pares = complemento do seguinte.
List<int> _zhlt01(AcState s) {
  final b = List<int>.filled(12, 0);
  b[11] = 0xD5;
  b[3] = s.turbo ? 0x08 : 0x00;
  var b7 = const {
    FanSpeed.auto: 0x00,
    FanSpeed.low: 0x60,
    FanSpeed.medium: 0x40,
    FanSpeed.high: 0x20,
  }[s.turbo ? FanSpeed.high : s.fan]!;
  if (s.power) b7 |= 0x02;
  b7 |= s.swing ? 0x04 : 0x08;
  b[7] = b7;
  b[9] = (const {
        AcMode.auto: 0x00,
        AcMode.cool: 0x20,
        AcMode.dry: 0x40,
        AcMode.fan: 0x60,
        AcMode.heat: 0x80,
      }[s.mode]!) |
      (_temp(s, 16, 32) - 16);
  for (var i = 0; i < 12; i += 2) {
    b[i] = b[i + 1] ^ 0xFF;
  }
  return b;
}

// ---------------------------------------------------------------- Gree
List<int> _gree(AcState s) {
  final b = List<int>.filled(8, 0);
  _set(b, 0, 0, 3,
      const {AcMode.auto: 0, AcMode.cool: 1, AcMode.dry: 2, AcMode.fan: 3, AcMode.heat: 4}[s.mode]!);
  _set(b, 0, 3, 1, s.power ? 1 : 0);
  _set(b, 0, 4, 2,
      const {FanSpeed.auto: 0, FanSpeed.low: 1, FanSpeed.medium: 2, FanSpeed.high: 3}[s.fan]!);
  _set(b, 0, 6, 1, s.swing ? 1 : 0);
  _set(b, 0, 7, 1, s.sleep ? 1 : 0);
  _set(b, 1, 0, 4, _temp(s, 16, 30) - 16);
  _set(b, 2, 4, 1, s.turbo ? 1 : 0);
  _set(b, 2, 5, 1, s.display ? 1 : 0);
  _set(b, 3, 4, 4, 5); // unknown1
  _set(b, 4, 0, 4, s.swing ? 1 : 0); // SwingV auto/off
  _set(b, 5, 3, 3, 4); // unknown2
  var sum = 10;
  for (var i = 0; i < 4; i++) {
    sum += b[i] & 0x0F;
  }
  for (var i = 4; i < 7; i++) {
    sum += (b[i] >> 4) & 0x0F;
  }
  _set(b, 7, 4, 4, sum & 0x0F);
  return b;
}

List<int> _greePattern(AcState s) {
  final b = _gree(s);
  return [
    9000, 4500,
    ..._bits(b.sublist(0, 4), 620, 1600, 540),
    // 3 bits de rodapé 0b010 (LSB primeiro: 0,1,0)
    620, 540, 620, 1600, 620, 540,
    620, 19980,
    ..._bits(b.sublist(4), 620, 1600, 540),
    620, 19980,
  ];
}

// ----------------------------------------------------------- Kelvinator
List<int> _kelvinator(AcState s) {
  final b = List<int>.filled(16, 0);
  b[3] = 0x50;
  b[11] = 0x70;
  _set(b, 0, 0, 3,
      const {AcMode.auto: 0, AcMode.cool: 1, AcMode.dry: 2, AcMode.fan: 3, AcMode.heat: 4}[s.mode]!);
  _set(b, 0, 3, 1, s.power ? 1 : 0);
  final fan = const {
    FanSpeed.auto: 0,
    FanSpeed.low: 1,
    FanSpeed.medium: 3,
    FanSpeed.high: 5,
  }[s.fan]!;
  _set(b, 0, 4, 2, fan > 3 ? 3 : fan);
  _set(b, 0, 6, 1, s.swing ? 1 : 0);
  _set(b, 0, 7, 1, s.sleep ? 1 : 0);
  _set(b, 1, 0, 4, _temp(s, 16, 30) - 16);
  _set(b, 2, 4, 1, s.turbo ? 1 : 0);
  _set(b, 2, 5, 1, s.display ? 1 : 0);
  _set(b, 4, 0, 4, s.swing ? 1 : 0);
  _set(b, 14, 4, 3, fan);
  b[8] = b[0];
  b[9] = b[1];
  b[10] = b[2];
  for (final base in [0, 8]) {
    var sum = 10;
    for (var i = 0; i < 4; i++) {
      sum += b[base + i] & 0x0F;
    }
    for (var i = 4; i < 7; i++) {
      sum += (b[base + i] >> 4) & 0x0F;
    }
    _set(b, base + 7, 4, 4, sum & 0x0F);
  }
  return b;
}

List<int> _kelvinatorPattern(AcState s) {
  final b = _kelvinator(s);
  List<int> block(int base) => [
        9010, 4505,
        ..._bits(b.sublist(base, base + 4), 680, 1530, 510),
        680, 510, 680, 1530, 680, 510, // rodapé 0b010
        680, 19975,
        ..._bits(b.sublist(base + 4, base + 8), 680, 1530, 510),
        680, 39950,
      ];
  return [...block(0), ...block(8)];
}

// --------------------------------------------------------------- Midea
int _reverse8(int v) {
  var r = 0;
  for (var i = 0; i < 8; i++) {
    r = (r << 1) | ((v >> i) & 1);
  }
  return r;
}

List<int> _midea(AcState s) {
  final b = [0xA1, 0x82, 0x6F, 0xFF, 0xFF, 0x62];
  _set(b, 1, 0, 3,
      const {AcMode.cool: 0, AcMode.dry: 1, AcMode.auto: 2, AcMode.heat: 3, AcMode.fan: 4}[s.mode]!);
  _set(b, 1, 3, 2,
      const {FanSpeed.auto: 0, FanSpeed.low: 1, FanSpeed.medium: 2, FanSpeed.high: 3}[s.fan]!);
  _set(b, 1, 6, 1, s.sleep ? 1 : 0);
  _set(b, 1, 7, 1, s.power ? 1 : 0);
  b[2] = _temp(s, 17, 30) - 17; // useFahrenheit = 0
  var sum = 0;
  for (var i = 0; i < 5; i++) {
    sum = (sum + _reverse8(b[i])) & 0xFF;
  }
  b[5] = _reverse8((256 - sum) & 0xFF);
  return b;
}

List<int> _mideaPattern(AcState s) {
  final b = _midea(s);
  final frame = _frame(4480, 4480, b, 560, 1680, 560, msb: true, gap: 5600);
  final inverted = _frame(
      4480, 4480, [for (final x in b) x ^ 0xFF], 560, 1680, 560,
      msb: true, gap: 100000);
  return [...frame, ...inverted];
}

// -------------------------------------------------------------- Coolix
List<int> _coolix(AcState s) {
  if (!s.power) return [0xB2, 0x7B, 0xE0];
  const tempMap = [0, 1, 3, 2, 6, 7, 5, 4, 0xC, 0xD, 0x9, 0x8, 0xA, 0xB];
  final mode = const {
    AcMode.cool: 0,
    AcMode.dry: 1,
    AcMode.auto: 2,
    AcMode.heat: 3,
    AcMode.fan: 1, // sintético: dry + temp 0xE + fan auto
  }[s.mode]!;
  final tempCode =
      s.mode == AcMode.fan ? 0xE : tempMap[_temp(s, 17, 30) - 17];
  var fan = const {
    FanSpeed.low: 4,
    FanSpeed.medium: 2,
    FanSpeed.high: 1,
    FanSpeed.auto: 5,
  }[s.fan]!;
  if (s.mode == AcMode.auto || s.mode == AcMode.dry || s.mode == AcMode.fan) {
    if (s.fan == FanSpeed.auto) fan = 0;
  }
  final code = (0xB2 << 16) | (fan << 13) | (tempCode << 4) | (mode << 2);
  return [(code >> 16) & 0xFF, (code >> 8) & 0xFF, code & 0xFF];
}

List<int> _coolixPattern(AcState s) {
  final b = _coolix(s);
  final withComplement = <int>[];
  for (final x in b) {
    withComplement.addAll([x, x ^ 0xFF]);
  }
  return _frame(4692, 4416, withComplement, 552, 1656, 552,
      msb: true, gap: 5244, repeat: 1);
}

// ------------------------------------------------------------------ LG
int _lgCode(AcState s) {
  if (!s.power) return 0x88C0051;
  final mode = const {
    AcMode.cool: 0,
    AcMode.dry: 1,
    AcMode.fan: 2,
    AcMode.auto: 3,
    AcMode.heat: 4,
  }[s.mode]!;
  final fan = const {
    FanSpeed.low: 0,
    FanSpeed.medium: 2,
    FanSpeed.high: 4,
    FanSpeed.auto: 5,
  }[s.fan]!;
  final temp = _temp(s, 16, 30) - 15;
  var code = (0x88 << 20) | (mode << 12) | (temp << 8) | (fan << 4);
  final sum = (fan + temp + mode + 0) & 0xF;
  code |= sum;
  return code;
}

List<int> _lgBytes(AcState s) {
  final code = _lgCode(s);
  return [
    (code >> 20) & 0xFF,
    (code >> 12) & 0xFF,
    (code >> 4) & 0xFF,
    (code & 0xF) << 4,
  ];
}

List<int> _lgPattern(AcState s) {
  final code = _lgCode(s);
  final out = <int>[8500, 4250];
  for (var i = 27; i >= 0; i--) {
    out.add(550);
    out.add(((code >> i) & 1) == 1 ? 1600 : 550);
  }
  out.addAll([550, 39750]);
  return out;
}

// ------------------------------------------------------------- Samsung
List<int> _samsung(AcState s) {
  final b = [0x02, 0x92, 0x0F, 0, 0, 0, 0xF0, 0x01, 0x02, 0xAE, 0x71, 0, 0x15, 0xF0];
  _set(b, 5, 4, 1, s.sleep ? 1 : 0);
  _set(b, 6, 4, 2, s.power ? 3 : 0);
  _set(b, 9, 0, 3, s.swing ? 2 : 7);
  _set(b, 9, 5, 3, s.turbo ? 3 : 0);
  _set(b, 10, 0, 1, s.display ? 1 : 0);
  _set(b, 11, 0, 4, _temp(s, 16, 30) - 16);
  _set(b, 11, 5, 3,
      s.turbo
          ? 7
          : const {FanSpeed.auto: 0, FanSpeed.low: 2, FanSpeed.medium: 4, FanSpeed.high: 5}[s.fan]!);
  _set(b, 12, 0, 3,
      const {AcMode.auto: 0, AcMode.cool: 1, AcMode.dry: 2, AcMode.fan: 3, AcMode.heat: 4}[s.mode]!);
  _set(b, 13, 4, 2, s.power ? 3 : 0);
  for (final base in [0, 7]) {
    var bits = 0;
    int popcount(int v) {
      var c = 0;
      while (v != 0) {
        c += v & 1;
        v >>= 1;
      }
      return c;
    }

    bits += popcount(b[base]);
    bits += popcount(b[base + 1] & 0x0F);
    bits += popcount(b[base + 2] & 0xF0);
    for (var i = 3; i < 7; i++) {
      bits += popcount(b[base + i]);
    }
    final check = bits ^ 0xFF;
    _set(b, base + 1, 4, 4, check & 0x0F);
    _set(b, base + 2, 0, 4, (check >> 4) & 0x0F);
  }
  return b;
}

List<int> _samsungPattern(AcState s) {
  final b = _samsung(s);
  return [
    690, 17844,
    ..._frame(3086, 8864, b.sublist(0, 7), 586, 1432, 436, gap: 2886),
    ..._frame(3086, 8864, b.sublist(7), 586, 1432, 436, gap: 97114),
  ];
}

// -------------------------------------------------------------- Daikin
List<int> _daikin(AcState s) {
  final b = List<int>.filled(35, 0);
  const template = {
    0: 0x11, 1: 0xDA, 2: 0x27, 4: 0xC5,
    8: 0x11, 9: 0xDA, 10: 0x27, 12: 0x42,
    16: 0x11, 17: 0xDA, 18: 0x27, 21: 0x49, 22: 0x1E,
    24: 0xB0, 27: 0x06, 28: 0x60, 31: 0xC0,
  };
  template.forEach((i, v) => b[i] = v);
  _set(b, 21, 0, 1, s.power ? 1 : 0);
  _set(b, 21, 3, 1, 1);
  _set(b, 21, 4, 3,
      const {AcMode.auto: 0, AcMode.dry: 2, AcMode.cool: 3, AcMode.heat: 4, AcMode.fan: 6}[s.mode]!);
  b[22] = _temp(s, 16, 30) * 2;
  _set(b, 24, 0, 4, s.swing ? 0xF : 0);
  _set(b, 24, 4, 4,
      const {FanSpeed.low: 3, FanSpeed.medium: 5, FanSpeed.high: 7, FanSpeed.auto: 10}[s.fan]!);
  _set(b, 25, 0, 4, s.swing ? 0xF : 0);
  _set(b, 29, 0, 1, s.turbo ? 1 : 0);
  b[7] = _sum(b, 0, 7);
  b[15] = _sum(b, 8, 15);
  b[34] = _sum(b, 16, 34);
  return b;
}

List<int> _daikinPattern(AcState s) {
  final b = _daikin(s);
  final out = <int>[];
  // Líder: 5 bits zero.
  for (var i = 0; i < 5; i++) {
    out.addAll([428, 428]);
  }
  out.addAll([428, 29428]);
  for (final (start, end) in [(0, 8), (8, 16), (16, 35)]) {
    out.addAll(_frame(3650, 1623, b.sublist(start, end), 428, 1280, 428,
        gap: 29428));
  }
  return out;
}

// ------------------------------------------------------------- Fujitsu
List<int> _fujitsu(AcState s) {
  if (!s.power) {
    // Comando curto de desligar.
    return [0x14, 0x63, 0x00, 0x10, 0x10, 0x02, 0xFD];
  }
  final b = List<int>.filled(16, 0);
  b[0] = 0x14;
  b[1] = 0x63;
  b[3] = 0x10;
  b[4] = 0x10;
  b[5] = 0xFE;
  b[6] = 9;
  b[7] = 0x30;
  _set(b, 8, 0, 1, 1); // turn-on
  _set(b, 8, 2, 6, (_temp(s, 16, 30) - 16) * 4);
  _set(b, 9, 0, 3,
      const {AcMode.auto: 0, AcMode.cool: 1, AcMode.dry: 2, AcMode.fan: 3, AcMode.heat: 4}[s.mode]!);
  _set(b, 10, 0, 3,
      const {FanSpeed.auto: 0, FanSpeed.high: 1, FanSpeed.medium: 2, FanSpeed.low: 3}[s.fan]!);
  _set(b, 10, 4, 2, s.swing ? 3 : 0);
  _set(b, 14, 5, 1, 1);
  b[15] = (-_sum(b, 7, 15)) & 0xFF;
  return b;
}

List<int> _fujitsuPattern(AcState s) =>
    _frame(3324, 1574, _fujitsu(s), 448, 1182, 390, gap: 8100);

// ----------------------------------------------------------- Panasonic
List<int> _panasonic(AcState s) {
  final b = [
    0x02, 0x20, 0xE0, 0x04, 0, 0, 0, 0x06,
    0x02, 0x20, 0xE0, 0x04, 0, 0, 0, 0x80,
    0, 0, 0, 0x0E, 0xE0, 0, 0, 0x81, 0, 0, 0,
  ];
  _set(b, 13, 0, 1, s.power ? 1 : 0);
  _set(b, 13, 4, 3,
      const {AcMode.auto: 0, AcMode.dry: 2, AcMode.cool: 3, AcMode.heat: 4, AcMode.fan: 6}[s.mode]!);
  _set(b, 14, 1, 5, s.mode == AcMode.fan ? 27 : _temp(s, 16, 30));
  _set(b, 16, 0, 4, s.swing ? 0xF : 3);
  _set(b, 16, 4, 4,
      const {FanSpeed.low: 4, FanSpeed.medium: 5, FanSpeed.high: 6, FanSpeed.auto: 10}[s.fan]!);
  _set(b, 21, 5, 1, s.turbo ? 1 : 0); // Powerful
  b[26] = (0xF4 + _sum(b, 0, 26)) & 0xFF;
  return b;
}

List<int> _panasonicPattern(AcState s) {
  final b = _panasonic(s);
  return [
    ..._frame(3456, 1728, b.sublist(0, 8), 432, 1296, 432, gap: 10000),
    ..._frame(3456, 1728, b.sublist(8), 432, 1296, 432, gap: 100000),
  ];
}

// ------------------------------------------------------------- Toshiba
List<int> _toshiba(AcState s) {
  final b = [0xF2, 0x0D, 0x03, 0xFC, 0x01, 0, 0, 0, 0];
  _set(b, 5, 0, 3, s.swing ? 1 : 2);
  _set(b, 5, 4, 4, _temp(s, 17, 30) - 17);
  _set(b, 6, 0, 3,
      !s.power
          ? 7
          : const {AcMode.auto: 0, AcMode.cool: 1, AcMode.dry: 2, AcMode.heat: 3, AcMode.fan: 4}[s.mode]!);
  _set(b, 6, 5, 3,
      const {FanSpeed.auto: 0, FanSpeed.low: 2, FanSpeed.medium: 3, FanSpeed.high: 5}[s.fan]!);
  var xor = 0;
  for (var i = 0; i < 8; i++) {
    xor ^= b[i];
  }
  b[8] = xor;
  return b;
}

List<int> _toshibaPattern(AcState s) => _frame(
    4400, 4300, _toshiba(s), 580, 1600, 490,
    msb: true, gap: 7400, repeat: 1);

// -------------------------------------------------------------- TCL112
List<int> _tcl112(AcState s) {
  final b = [0x23, 0xCB, 0x26, 0x01, 0x00, 0x24, 0x03, 0x07, 0x40, 0, 0, 0, 0, 0x03];
  _set(b, 5, 2, 1, s.power ? 1 : 0);
  _set(b, 5, 6, 1, s.display ? 0 : 1); // Light invertido
  _set(b, 6, 0, 4,
      const {AcMode.heat: 1, AcMode.dry: 2, AcMode.cool: 3, AcMode.fan: 7, AcMode.auto: 8}[s.mode]!);
  _set(b, 6, 5, 1, s.turbo ? 1 : 0);
  _set(b, 7, 0, 4, 31 - _temp(s, 16, 30));
  _set(b, 8, 0, 3,
      s.turbo || s.mode == AcMode.fan
          ? 5
          : const {FanSpeed.auto: 0, FanSpeed.low: 2, FanSpeed.medium: 3, FanSpeed.high: 5}[s.fan]!);
  _set(b, 8, 3, 3, s.swing ? 7 : 0);
  b[13] = _sum(b, 0, 13);
  return b;
}

// ---------------------------------------------------------------- York
List<int> _york(AcState s) {
  final b = [
    0x08, 0x10, 0x07, 0x02, 0x40, 0x08, 0x03, 0x18,
    0x01, 0x60, 0, 0, 0, 0, 0xEC, 0, 0,
  ];
  _set(b, 6, 0, 4, 1); // tecla power
  _set(b, 7, 0, 4,
      const {FanSpeed.low: 1, FanSpeed.medium: 2, FanSpeed.high: 3, FanSpeed.auto: 8}[s.fan]!);
  _set(b, 7, 4, 1, s.power ? 1 : 0);
  _set(b, 8, 0, 4,
      const {AcMode.heat: 1, AcMode.cool: 2, AcMode.dry: 3, AcMode.fan: 4, AcMode.auto: 8}[s.mode]!);
  _set(b, 9, 2, 6, _temp(s, 18, 30));
  if (s.sleep) b[12] = 0x60;
  _set(b, 13, 0, 1, s.swing ? 1 : 0);
  var crc = 0;
  for (var i = 0; i < 14; i++) {
    crc ^= b[i];
    for (var bit = 0; bit < 8; bit++) {
      crc = (crc & 1) != 0 ? (crc >> 1) ^ 0xA001 : crc >> 1;
    }
  }
  b[15] = crc & 0xFF;
  b[16] = (crc >> 8) & 0xFF;
  return b;
}

// ----------------------------------------------------------- Whirlpool
List<int> _whirlpool(AcState s) {
  final b = List<int>.filled(21, 0);
  b[0] = 0x83;
  b[1] = 0x06;
  b[6] = 0x80;
  _set(b, 2, 0, 2,
      const {FanSpeed.auto: 0, FanSpeed.high: 1, FanSpeed.medium: 2, FanSpeed.low: 3}[s.fan]!);
  _set(b, 2, 2, 1, s.power ? 1 : 0);
  _set(b, 2, 3, 1, s.sleep ? 1 : 0);
  _set(b, 2, 7, 1, s.swing ? 1 : 0);
  _set(b, 3, 0, 3,
      const {AcMode.heat: 0, AcMode.auto: 1, AcMode.cool: 2, AcMode.dry: 3, AcMode.fan: 4}[s.mode]!);
  _set(b, 3, 4, 4, _temp(s, 18, 30) - 18);
  if (s.turbo) {
    _set(b, 5, 4, 1, 1);
    _set(b, 5, 7, 1, 1);
  }
  _set(b, 6, 5, 1, s.display ? 0 : 1); // LightOff invertido
  _set(b, 8, 6, 1, s.swing ? 1 : 0);
  b[15] = 0x01; // comando: power
  var xor1 = 0;
  for (var i = 2; i < 12; i++) {
    xor1 ^= b[i];
  }
  b[13] = xor1;
  var xor2 = 0;
  for (var i = 14; i < 20; i++) {
    xor2 ^= b[i];
  }
  b[20] = xor2;
  return b;
}

List<int> _whirlpoolPattern(AcState s) {
  final b = _whirlpool(s);
  return [
    ..._frame(8950, 4484, b.sublist(0, 6), 597, 1649, 533, gap: 7920),
    ..._frame(0, 0, b.sublist(6, 14), 597, 1649, 533, gap: 7920),
    ..._frame(0, 0, b.sublist(14), 597, 1649, 533, gap: 100000),
  ];
}

// ----------------------------------------------------------- Carrier64
List<int> _carrier(AcState s) {
  var value = 0x109000002C2A5584;
  int setField(int v, int shift, int width, int field) {
    final mask = ((1 << width) - 1) << shift;
    return (v & ~mask) | ((field << shift) & mask);
  }

  value = setField(
      value,
      20,
      2,
      const {AcMode.heat: 1, AcMode.cool: 2, AcMode.fan: 3}[s.mode] ?? 2);
  value = setField(value, 22, 2,
      const {FanSpeed.auto: 0, FanSpeed.low: 1, FanSpeed.medium: 2, FanSpeed.high: 3}[s.fan]!);
  value = setField(value, 24, 4, _temp(s, 16, 30) - 16);
  value = setField(value, 29, 1, s.swing ? 1 : 0);
  value = setField(value, 36, 1, s.power ? 1 : 0);
  value = setField(value, 39, 1, s.sleep ? 1 : 0);
  var sum = 0;
  for (var shift = 20; shift < 64; shift += 4) {
    sum += (value >> shift) & 0xF;
  }
  value = setField(value, 16, 4, sum & 0xF);
  return [for (var i = 0; i < 8; i++) (value >> (8 * i)) & 0xFF];
}

List<int> _carrierPattern(AcState s) =>
    _frame(8940, 4556, _carrier(s), 503, 1736, 615);

// ---------------------------------------------------------- Hitachi344
List<int> _hitachi(AcState s) {
  final b = List<int>.filled(43, 0);
  b[0] = 0x01;
  b[1] = 0x10;
  b[3] = 0x40;
  b[5] = 0xFF;
  b[7] = 0xCC;
  b[9] = 0x92;
  b[27] = 0xE1;
  b[33] = 0x80;
  b[35] = 0x03;
  b[11] = 0x13; // botão power/mode
  _set(b, 13, 2, 6, s.mode == AcMode.fan ? 27 : _temp(s, 16, 30));
  _set(b, 25, 0, 4,
      const {AcMode.fan: 1, AcMode.cool: 3, AcMode.dry: 5, AcMode.heat: 6, AcMode.auto: 3}[s.mode]!);
  _set(b, 25, 4, 4,
      const {FanSpeed.low: 2, FanSpeed.medium: 3, FanSpeed.high: 4, FanSpeed.auto: 5}[s.fan]!);
  _set(b, 27, 4, 1, s.power ? 1 : 0);
  _set(b, 35, 0, 3, s.swing ? 0 : 3);
  _set(b, 37, 5, 1, s.swing ? 1 : 0);
  // Pares ímpar/par: byte par = complemento do ímpar anterior.
  for (var i = 4; i < 43; i += 2) {
    b[i] = b[i - 1] ^ 0xFF;
  }
  return b;
}

// ---------------------------------------------------------- Mitsubishi
List<int> _mitsubishi(AcState s) {
  final b = List<int>.filled(18, 0);
  const head = [0x23, 0xCB, 0x26, 0x01, 0x00, 0x20, 0x08, 0x06, 0x30, 0x45, 0x67];
  for (var i = 0; i < head.length; i++) {
    b[i] = head[i];
  }
  _set(b, 5, 5, 1, s.power ? 1 : 0);
  _set(b, 6, 3, 3,
      const {AcMode.heat: 1, AcMode.dry: 2, AcMode.cool: 3, AcMode.auto: 4, AcMode.fan: 7}[s.mode]!);
  _set(b, 7, 0, 4, _temp(s, 16, 30) - 16);
  b[8] = const {
    AcMode.auto: 0x30,
    AcMode.heat: 0x30,
    AcMode.cool: 0x36,
    AcMode.dry: 0x32,
    AcMode.fan: 0x37,
  }[s.mode]!;
  if (s.fan == FanSpeed.auto) {
    _set(b, 9, 0, 3, 0);
    _set(b, 9, 7, 1, 1);
  } else {
    _set(b, 9, 0, 3,
        const {FanSpeed.low: 1, FanSpeed.medium: 2, FanSpeed.high: 4}[s.fan]!);
    _set(b, 9, 7, 1, 0);
  }
  _set(b, 9, 3, 3, s.swing ? 7 : 0);
  _set(b, 9, 6, 1, 1);
  b[17] = _sum(b, 0, 17);
  return b;
}

// --------------------------------------------------------------- Haier
List<int> _haier(AcState s) {
  final b = [0xA5, 0x91, 0x20, 0x00, 0x0C, 0xC0, 0x00, 0x00, 0x00];
  _set(b, 1, 0, 4, s.power ? 1 : 0); // comando on/off
  _set(b, 1, 4, 4, _temp(s, 16, 30) - 16);
  _set(b, 2, 6, 2, s.swing ? 3 : 0);
  _set(b, 5, 6, 2,
      const {FanSpeed.auto: 0, FanSpeed.high: 1, FanSpeed.medium: 2, FanSpeed.low: 3}[s.fan]!);
  _set(b, 6, 5, 3,
      const {AcMode.auto: 0, AcMode.cool: 1, AcMode.dry: 2, AcMode.heat: 3, AcMode.fan: 4}[s.mode]!);
  _set(b, 7, 6, 1, s.sleep ? 1 : 0);
  b[8] = _sum(b, 0, 8);
  return b;
}

List<int> _haierPattern(AcState s) => [
      3000, 3000,
      ..._frame(3000, 4300, _haier(s), 520, 1650, 650,
          msb: true, gap: 150000),
    ];

// --------------------------------------------------------------- Sharp
List<int> _sharp(AcState s) {
  final b = [0xAA, 0x5A, 0xCF, 0x10, 0x00, 0x01, 0x00, 0x00, 0x08, 0x80, 0x00, 0xE0, 0x01];
  if (s.mode == AcMode.auto || s.mode == AcMode.dry) {
    b[4] = 0;
  } else {
    b[4] = 0xC0 | (_temp(s, 16, 30) - 15);
  }
  _set(b, 5, 4, 4, s.power ? 3 : 2);
  _set(b, 6, 0, 2,
      const {AcMode.auto: 0, AcMode.heat: 1, AcMode.cool: 2, AcMode.dry: 3, AcMode.fan: 0}[s.mode]!);
  _set(b, 6, 4, 3,
      const {FanSpeed.auto: 2, FanSpeed.low: 4, FanSpeed.medium: 3, FanSpeed.high: 5}[s.fan]!);
  _set(b, 8, 0, 3, s.swing ? 7 : 2);
  var x = 0;
  for (var i = 0; i < 12; i++) {
    x ^= b[i];
  }
  x ^= b[12] & 0x0F;
  _set(b, 12, 4, 4, (x ^ (x >> 4)) & 0x0F);
  return b;
}

// --------------------------------------------------------------- Kelon
List<int> _kelon(AcState s) {
  final b = [0x83, 0x06, 0x00, 0x00, 0x00, 0x00];
  _set(b, 2, 0, 2,
      const {FanSpeed.auto: 0, FanSpeed.high: 1, FanSpeed.medium: 2, FanSpeed.low: 3}[s.fan]!);
  // Power é toggle nesta família: bit só quando se quer alternar.
  // O assistente/controle envia o frame com o bit para ligar/desligar.
  _set(b, 2, 2, 1, 1);
  _set(b, 2, 3, 1, s.sleep ? 1 : 0);
  _set(b, 2, 7, 1, s.swing ? 1 : 0);
  _set(b, 3, 0, 3,
      const {AcMode.heat: 0, AcMode.auto: 1, AcMode.cool: 2, AcMode.dry: 3, AcMode.fan: 4}[s.mode]!);
  _set(b, 3, 4, 4, _temp(s, 18, 30) - 18);
  if (s.turbo) {
    _set(b, 5, 4, 1, 1);
    _set(b, 5, 7, 1, 1);
  }
  return b;
}

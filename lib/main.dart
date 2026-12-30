// SPDX-FileCopyrightText: 2026 Carlos Vera / Grupo Associar
// SPDX-License-Identifier: GPL-3.0-or-later

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'catalog.dart';
import 'ir_protocols.dart';
import 'profiles.dart';

void main() => runApp(const ControleAgrattoApp());

// Paleta clara vintage (anos 70/80), pensada para leitura em campo/sol.
const _cream = Color(0xFFFFF6E3);
const _paper = Color(0xFFFFFDF6);
const _ink = Color(0xFF24312B);
const _petrol = Color(0xFF14555A);
const _sage = Color(0xFF5F8F6E);
const _mint = Color(0xFFDCEFE3);
const _mustard = Color(0xFFD9A441);
const _mustardDark = Color(0xFF8A5A00);
const _burntOrange = Color(0xFFC65D2E);
const _outline = Color(0xFF8A7D68);
const _accent = _burntOrange;

class ControleAgrattoApp extends StatelessWidget {
  const ControleAgrattoApp({super.key});

  @override
  Widget build(BuildContext context) {
    const scheme = ColorScheme.light(
      primary: _petrol,
      onPrimary: _cream,
      secondary: _sage,
      onSecondary: Colors.white,
      tertiary: _burntOrange,
      onTertiary: Colors.white,
      surface: _paper,
      onSurface: _ink,
      surfaceContainerLowest: _paper,
      surfaceContainerLow: Color(0xFFFFF1D6),
      surfaceContainer: _mint,
      surfaceContainerHigh: Color(0xFFF3E4C2),
      onSurfaceVariant: Color(0xFF4C5A52),
      outline: _outline,
      outlineVariant: Color(0xFFD8C7A5),
      error: Color(0xFFB3261E),
      onError: Colors.white,
      errorContainer: Color(0xFFF9DEDC),
      onErrorContainer: Color(0xFF5F1410),
    );
    return MaterialApp(
      title: 'MinusControl',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Roboto',
        brightness: Brightness.light,
        scaffoldBackgroundColor: _cream,
        colorScheme: scheme,
        appBarTheme: const AppBarTheme(
          backgroundColor: _cream,
          foregroundColor: _ink,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          titleTextStyle: TextStyle(
            fontFamily: 'Roboto',
            color: _ink,
            fontSize: 22,
            fontWeight: FontWeight.w900,
            letterSpacing: .2,
          ),
        ),
        cardTheme: CardThemeData(
          color: _paper,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: Color(0xFFD8C7A5), width: 1.2),
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: _paper,
          indicatorColor: _mint,
          surfaceTintColor: Colors.transparent,
          iconTheme: WidgetStateProperty.resolveWith(
            (states) => IconThemeData(
              color: states.contains(WidgetState.selected) ? _petrol : _ink,
            ),
          ),
          labelTextStyle: WidgetStateProperty.resolveWith(
            (states) => TextStyle(
              fontFamily: 'Roboto',
              color: states.contains(WidgetState.selected) ? _petrol : _ink,
              fontWeight: states.contains(WidgetState.selected)
                  ? FontWeight.w800
                  : FontWeight.w600,
            ),
          ),
        ),
        badgeTheme: const BadgeThemeData(
          backgroundColor: _burntOrange,
          textColor: _cream,
          textStyle: TextStyle(
            fontFamily: 'Roboto',
            fontWeight: FontWeight.w800,
          ),
        ),
        chipTheme: ChipThemeData(
          backgroundColor: _paper,
          selectedColor: _mint,
          side: const BorderSide(color: _outline),
          labelStyle: const TextStyle(
            fontFamily: 'Roboto',
            color: _ink,
            fontWeight: FontWeight.w700,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 52),
            textStyle: const TextStyle(
              fontFamily: 'Roboto',
              color: _cream,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 52),
            foregroundColor: _petrol,
            side: const BorderSide(color: _petrol, width: 1.4),
            backgroundColor: _paper,
            textStyle: const TextStyle(
              fontFamily: 'Roboto',
              color: _petrol,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: _paper,
          labelStyle: const TextStyle(color: _ink),
          hintStyle: const TextStyle(color: Color(0xFF5B6B62)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: _outline),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: _outline),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: _petrol, width: 2),
          ),
        ),
        switchTheme: SwitchThemeData(
          thumbColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected) ? _cream : _paper,
          ),
          trackColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? _sage
                : const Color(0xFFD8C7A5),
          ),
        ),
        dividerTheme: const DividerThemeData(color: Color(0xFFD8C7A5)),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

/// Logo vintage original do MinusControl: placa esmaltada circular
/// anos 70/80 com o símbolo −|▶. Não usa marcas de fabricantes.
class VintageLogo extends StatelessWidget {
  const VintageLogo({super.key, this.size = 72, this.showName = true});

  final double size;
  final bool showName;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'MinusControl',
      image: true,
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: _VintageLogoPainter(showName: showName)),
      ),
    );
  }
}

class _VintageLogoPainter extends CustomPainter {
  const _VintageLogoPainter({required this.showName});
  final bool showName;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final r = size.shortestSide / 2;
    void circle(
      double radius,
      Color color, [
      PaintingStyle style = PaintingStyle.fill,
      double width = 1,
    ]) {
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = color
          ..style = style
          ..strokeWidth = width,
      );
    }

    circle(r, _petrol);
    circle(r * .94, _mustard);
    circle(r * .86, _cream);
    circle(r * .78, _sage, PaintingStyle.stroke, r * .045);
    circle(r * .70, _mint);

    // Faixas retrô inferiores.
    final stripePaint = Paint()..style = PaintingStyle.fill;
    final stripeColors = [_burntOrange, _mustard, _sage];
    for (var i = 0; i < stripeColors.length; i++) {
      stripePaint.color = stripeColors[i];
      final y = center.dy + r * (.43 + i * .11);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(center.dx, y),
            width: r * (1.12 - i * .16),
            height: r * .075,
          ),
          Radius.circular(r * .04),
        ),
        stripePaint,
      );
    }

    // Símbolo −|▶ desenhado, sem depender de fonte.
    final symbol = Paint()
      ..color = _petrol
      ..style = PaintingStyle.fill;
    final minusY = center.dy - r * .18;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(center.dx - r * .38, minusY),
          width: r * .42,
          height: r * .13,
        ),
        Radius.circular(r * .06),
      ),
      symbol,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(center.dx - r * .08, minusY),
          width: r * .11,
          height: r * .48,
        ),
        Radius.circular(r * .05),
      ),
      symbol,
    );
    final play = Path()
      ..moveTo(center.dx + r * .12, minusY - r * .27)
      ..lineTo(center.dx + r * .12, minusY + r * .27)
      ..lineTo(center.dx + r * .58, minusY)
      ..close();
    canvas.drawPath(play, Paint()..color = _burntOrange);

    if (showName && size.width >= 56) {
      final painter = TextPainter(
        text: TextSpan(
          text: 'MINUSCONTROL',
          style: TextStyle(
            fontFamily: 'Roboto',
            color: _ink,
            fontSize: r * .17,
            fontWeight: FontWeight.w900,
            letterSpacing: r * .018,
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout(maxWidth: r * 1.55);
      painter.paint(
        canvas,
        Offset(center.dx - painter.width / 2, center.dy + r * .13),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _VintageLogoPainter oldDelegate) =>
      oldDelegate.showName != showName;
}

/// Selo vintage original por marca: iniciais e cor clara determinística.
/// Não reproduz logotipos proprietários de fabricantes.
class BrandBadge extends StatelessWidget {
  const BrandBadge({super.key, required this.brand, this.size = 52});

  final String brand;
  final double size;

  static const _palettes = <(Color, Color, Color)>[
    (Color(0xFFDCEFE3), _petrol, _sage),
    (Color(0xFFFFE3B3), Color(0xFF6B4300), _mustard),
    (Color(0xFFFFDCCB), Color(0xFF7A2E12), _burntOrange),
    (Color(0xFFD7EAF2), Color(0xFF123F52), Color(0xFF4E7E96)),
    (Color(0xFFF3E4C2), Color(0xFF5A4312), Color(0xFFB98A2F)),
    (Color(0xFFE4E7D8), Color(0xFF33451F), Color(0xFF7A8B55)),
  ];

  String get _initials {
    final words = brand
        .trim()
        .split(RegExp(r'[^A-Za-zÀ-ÿ0-9]+'))
        .where((w) => w.isNotEmpty)
        .toList();
    if (words.isEmpty) return '?';
    if (words.length == 1) {
      return words.first
          .substring(0, math.min(2, words.first.length))
          .toUpperCase();
    }
    return (words[0][0] + words[1][0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final seed = brand.toLowerCase().codeUnits.fold<int>(0, (a, b) => a + b);
    final (bg, fg, ring) = _palettes[seed % _palettes.length];
    return Semantics(
      label: brand,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(size * .28),
          border: Border.all(color: ring, width: 2),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1A24312B),
              blurRadius: 3,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              left: size * .14,
              right: size * .14,
              bottom: size * .14,
              child: Row(
                children: [
                  for (final color in [_burntOrange, _mustard, _sage])
                    Expanded(
                      child: Container(
                        height: math.max(2, size * .055),
                        color: color,
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.only(bottom: size * .12),
              child: Text(
                _initials,
                style: TextStyle(
                  color: fg,
                  fontSize: size * .34,
                  fontWeight: FontWeight.w900,
                  letterSpacing: .5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Textos ES/PT. Clave -> [español, português].
const _strings = <String, List<String>>{
  'control': ['Control', 'Controle'],
  'tagline': [
    'Control IR vintage para aire acondicionado',
    'Controle IR vintage para ar-condicionado',
  ],
  'search': ['Buscar', 'Buscar'],
  'profiles': ['Perfiles', 'Perfis'],
  'favorites': ['Favoritos', 'Favoritos'],
  'addFavorite': ['Guardar favorito', 'Guardar favorito'],
  'removeFavorite': ['Quitar favorito', 'Tirar favorito'],
  'favoriteSaved': ['Favorito guardado', 'Favorito guardado'],
  'favoriteRemoved': [
    'Favorito quitado. El perfil sigue guardado.',
    'Favorito tirado. O perfil continua guardado.',
  ],
  'alreadyFavorite': ['Ya está en Favoritos', 'Já está nos Favoritos'],
  'favoritesFullTitle': [
    'Favoritos llenos (10/10)',
    'Favoritos cheios (10/10)',
  ],
  'favoritesFullBody': [
    'Ya tienes 10 favoritos. Elige uno para reemplazar o cancela. Nada se borra automáticamente y el perfil reemplazado sigue guardado en Perfiles.',
    'Você já tem 10 favoritos. Escolha um para substituir ou cancele. Nada é apagado automaticamente e o perfil substituído continua guardado em Perfis.',
  ],
  'replaceThis': ['Reemplazar este', 'Substituir este'],
  'noFavorites': [
    'Todavía no tienes favoritos',
    'Você ainda não tem favoritos',
  ],
  'noFavoritesBody': [
    'Guarda hasta 10 equipos de uso frecuente para abrir su control en un toque.',
    'Guarde até 10 aparelhos de uso frequente para abrir o controle em um toque.',
  ],
  'goSearch': ['Buscar mi equipo', 'Buscar meu aparelho'],
  'favoritesHint': [
    'Toca un favorito para abrir su control. Máximo 10.',
    'Toque num favorito para abrir o controle. Máximo 10.',
  ],
  'moveUp': ['Subir', 'Subir'],
  'moveDown': ['Bajar', 'Descer'],
  'saveProfileOnly': ['Solo perfil', 'Só perfil'],
  'saveFavorite': ['Guardar favorito', 'Guardar favorito'],
  'favoriteName': [
    'Nombre del favorito (cliente / sala / equipo)',
    'Nome do favorito (cliente / sala / aparelho)',
  ],
  'settings': ['Ajustes', 'Ajustes'],
  'noIrTitle': [
    'Este teléfono no tiene emisor infrarrojo',
    'Este telefone não tem emissor infravermelho',
  ],
  'noIrBody': [
    'Sin emisor IR el teléfono no puede comandar el equipo. Puedes usar el modo simulación o la puente ESP32 Wi-Fi en Ajustes.',
    'Sem emissor IR o telefone não comanda o aparelho. Use o modo simulação ou a ponte ESP32 Wi-Fi em Ajustes.',
  ],
  'irOk': [
    'Emisor IR detectado. Apunta la parte superior del teléfono al equipo.',
    'Emissor IR detectado. Aponte o topo do telefone para o aparelho.',
  ],
  'simulation': ['Modo simulación (no envía)', 'Modo simulação (não envia)'],
  'sent': ['Señal enviada', 'Sinal enviado'],
  'notSentSim': [
    'Simulación: comando no enviado.',
    'Simulação: comando não enviado.',
  ],
  'off': ['Apagado', 'Desligado'],
  'turnOn': ['Encender', 'Ligar'],
  'turnOff': ['Apagar', 'Desligar'],
  'mode': ['Modo', 'Modo'],
  'fan': ['Ventilador', 'Ventilador'],
  'auto': ['Auto', 'Auto'],
  'cool': ['Frío', 'Frio'],
  'heat': ['Calor', 'Aquecer'],
  'dry': ['Seco', 'Seco'],
  'fanOnly': ['Ventilador', 'Ventilador'],
  'low': ['Baja', 'Baixa'],
  'medium': ['Media', 'Média'],
  'high': ['Alta', 'Alta'],
  'swing': ['Swing (oscilación)', 'Swing (oscilação)'],
  'turbo': ['Turbo', 'Turbo'],
  'sleep': ['Sleep / noche', 'Sleep / noite'],
  'display': ['Display del equipo', 'Display do aparelho'],
  'timer': ['Timer apagar (app abierta)', 'Timer desligar (app aberta)'],
  'noTimer': ['Sin timer', 'Sem timer'],
  'searchHint': [
    'Marca o modelo: elgin eco inverter, HWFI, midea springer…',
    'Marca ou modelo: elgin eco inverter, HWFI, midea springer…',
  ],
  'testWizard': ['Probar compatibilidad', 'Testar compatibilidade'],
  'candidates': ['candidatos', 'candidatos'],
  'confirmed': ['código confirmado', 'código confirmado'],
  'likely': ['familia probable', 'família provável'],
  'unknown': [
    'sin código confirmado: probar familia genérica',
    'sem código confirmado: testar família genérica',
  ],
  'tryAll': [
    'No sé la marca: probar todas las familias',
    'Não sei a marca: testar todas as famílias',
  ],
  'wizardTitle': [
    'Asistente de compatibilidad',
    'Assistente de compatibilidade',
  ],
  'wizardBody': [
    'Apunta al equipo y envía la prueba (encender, frío 23°C). Si pita o enciende, respondió.',
    'Aponte para o aparelho e envie o teste (ligar, frio 23°C). Se apitar ou ligar, respondeu.',
  ],
  'sendTest': ['Enviar prueba', 'Enviar teste'],
  'responded': ['Respondió', 'Respondeu'],
  'notResponded': ['No respondió, siguiente', 'Não respondeu, próximo'],
  'skip': ['Saltar', 'Pular'],
  'back': ['Volver', 'Voltar'],
  'candidateOf': ['Candidato', 'Candidato'],
  'saveProfile': ['Guardar perfil ideal', 'Guardar perfil ideal'],
  'profileName': ['Nombre (cliente / sala)', 'Nome (cliente / sala)'],
  'brand': ['Marca', 'Marca'],
  'model': ['Modelo', 'Modelo'],
  'family': ['Familia IR', 'Família IR'],
  'noneResponded': [
    'Ninguna familia respondió. Revisa emisor IR, distancia y modelo exacto de la etiqueta.',
    'Nenhuma família respondeu. Confira emissor IR, distância e modelo exato da etiqueta.',
  ],
  'saved': ['Perfil guardado', 'Perfil guardado'],
  'open': ['Abrir', 'Abrir'],
  'edit': ['Editar', 'Editar'],
  'delete': ['Borrar', 'Excluir'],
  'favorite': ['Favorito', 'Favorito'],
  'export': ['Exportar JSON', 'Exportar JSON'],
  'import': ['Importar JSON', 'Importar JSON'],
  'pasteJson': ['Pega el JSON de perfiles', 'Cole o JSON de perfis'],
  'cancel': ['Cancelar', 'Cancelar'],
  'save': ['Guardar', 'Guardar'],
  'noProfiles': [
    'Todavía no hay perfiles. Busca tu equipo y prueba compatibilidad.',
    'Ainda não há perfis. Busque seu aparelho e teste a compatibilidade.',
  ],
  'language': ['Idioma', 'Idioma'],
  'esp32': ['Puente ESP32 Wi-Fi (sin IR)', 'Ponte ESP32 Wi-Fi (sem IR)'],
  'esp32Body': [
    'Para teléfonos sin emisor: un ESP32 con LED IR en la red local recibe los timings por HTTP POST a /ir. No probado en hardware por nosotros.',
    'Para telefones sem emissor: um ESP32 com LED IR na rede local recebe os timings por HTTP POST em /ir. Não testado em hardware por nós.',
  ],
  'esp32Url': ['URL del ESP32', 'URL do ESP32'],
  'useEsp32': ['Enviar por ESP32', 'Enviar pelo ESP32'],
  'coverage': ['Cobertura honesta', 'Cobertura honesta'],
  'coverageBody': [
    'La cobertura es por familia de protocolo, no por cada modelo. Modelos no probados en equipo real pueden no responder; el asistente prueba candidatos en orden hasta encontrar el ideal.',
    'A cobertura é por família de protocolo, não por cada modelo. Modelos não testados em aparelho real podem não responder; o assistente testa candidatos em ordem até achar o ideal.',
  ],
  'activeProfile': ['Perfil activo', 'Perfil ativo'],
  'history': ['Historial de pruebas', 'Histórico de testes'],
  'timerDone': [
    'Timer terminó: comando de apagar enviado.',
    'Timer terminou: comando de desligar enviado.',
  ],
};

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const _channel = MethodChannel('app.controleagratto/ir');

  int _tab = 0;
  bool _pt = false;
  bool? _hasIr;
  bool _simulation = false;
  bool _useEsp32 = false;
  final _espUrl = TextEditingController(text: 'http://192.168.4.1');
  String _status = '';
  String _brand = 'Agratto';
  String _model = '';
  IrFamily _family = IrFamily.gree;
  AcState _state = const AcState();
  List<AcProfile> _profiles = [];
  String? _activeProfileId;
  int _timerMinutes = 0;
  Timer? _timer;
  DateTime? _timerEnds;
  final _search = TextEditingController();
  List<CatalogEntry> _results = catalog;

  String t(String key) => _strings[key]![_pt ? 1 : 0];

  @override
  void initState() {
    super.initState();
    _pt = Platform.localeName.toLowerCase().startsWith('pt');
    _results = catalog;
    _init();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _search.dispose();
    _espUrl.dispose();
    super.dispose();
  }

  Future<String?> _load(String key) async {
    try {
      return await _channel.invokeMethod<String>('loadString', {'key': key});
    } catch (_) {
      return null;
    }
  }

  Future<void> _save(String key, String value) async {
    try {
      await _channel.invokeMethod('saveString', {'key': key, 'value': value});
    } catch (_) {}
  }

  Future<void> _init() async {
    bool has = false;
    try {
      has = await _channel.invokeMethod<bool>('hasIr') ?? false;
    } catch (_) {}
    final profilesRaw = await _load('profiles_v2');
    final settingsRaw = await _load('settings_v2');
    String? legacyFamily;
    try {
      legacyFamily = await _channel.invokeMethod<String>('loadFamily');
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _hasIr = has;
      _profiles = decodeProfiles(profilesRaw);
      if (settingsRaw != null) {
        try {
          final s = jsonDecode(settingsRaw) as Map;
          _pt = s['pt'] == true;
          _simulation = s['simulation'] == true;
          _useEsp32 = s['useEsp32'] == true;
          if (s['espUrl'] is String) _espUrl.text = s['espUrl'] as String;
          _brand = '${s['brand'] ?? _brand}';
          _model = '${s['model'] ?? ''}';
          _family =
              IrFamily.values.where((f) => f.name == s['family']).firstOrNull ??
              _family;
          _state = AcState.fromJson(
            Map<String, Object?>.from(s['state'] as Map? ?? const {}),
          );
          _activeProfileId = s['activeProfileId'] as String?;
        } catch (_) {}
      } else if (legacyFamily != null) {
        // Migración v1: familia guardada por la versión anterior.
        _family =
            IrFamily.values.where((f) => f.name == legacyFamily).firstOrNull ??
            _family;
      }
      _status = has ? t('irOk') : t('noIrTitle');
    });
  }

  Future<void> _persist() async {
    await _save('profiles_v2', encodeProfiles(_profiles));
    await _save(
      'settings_v2',
      jsonEncode({
        'pt': _pt,
        'simulation': _simulation,
        'useEsp32': _useEsp32,
        'espUrl': _espUrl.text,
        'brand': _brand,
        'model': _model,
        'family': _family.name,
        'state': _state.toJson(),
        'activeProfileId': _activeProfileId,
      }),
    );
  }

  Future<bool> _sendFamily(IrFamily family, AcState state) async {
    final pattern = buildPattern(family, state);
    if (_simulation) {
      setState(() => _status = t('notSentSim'));
      return false;
    }
    if (_useEsp32) {
      try {
        final client = HttpClient()
          ..connectionTimeout = const Duration(seconds: 4);
        final uri = Uri.parse('${_espUrl.text.trim()}/ir');
        final request = await client.postUrl(uri);
        request.headers.contentType = ContentType.json;
        request.write(
          jsonEncode({'carrierHz': family.carrierHz, 'pattern': pattern}),
        );
        final response = await request.close();
        await response.drain<void>();
        client.close();
        final ok = response.statusCode >= 200 && response.statusCode < 300;
        if (mounted) {
          setState(
            () => _status = ok
                ? '${t('sent')} (ESP32 · ${family.label})'
                : 'ESP32 HTTP ${response.statusCode}',
          );
        }
        return ok;
      } catch (e) {
        if (mounted) setState(() => _status = 'ESP32: $e');
        return false;
      }
    }
    if (_hasIr != true) {
      setState(() => _status = t('noIrTitle'));
      return false;
    }
    try {
      final ok = await _channel.invokeMethod<bool>('transmit', {
        'carrierHz': family.carrierHz,
        'pattern': pattern,
      });
      if (mounted) {
        setState(
          () => _status = ok == true
              ? '${t('sent')} (${family.label})'
              : 'IR error',
        );
      }
      return ok == true;
    } on PlatformException catch (e) {
      if (mounted) setState(() => _status = 'IR: ${e.message}');
      return false;
    }
  }

  void _update(AcState next, {bool send = true}) {
    setState(() => _state = next);
    final i = _profiles.indexWhere((p) => p.id == _activeProfileId);
    if (i >= 0) {
      _profiles[i] = _profiles[i].copyWith(state: next, family: _family);
    }
    _persist();
    if (send) _sendFamily(_family, next);
  }

  void _setTimer(int minutes) {
    _timer?.cancel();
    setState(() {
      _timerMinutes = minutes;
      _timerEnds = minutes == 0
          ? null
          : DateTime.now().add(Duration(minutes: minutes));
    });
    if (minutes > 0) {
      _timer = Timer(Duration(minutes: minutes), () {
        _update(_state.copyWith(power: false));
        if (mounted) {
          setState(() {
            _timerMinutes = 0;
            _timerEnds = null;
            _status = t('timerDone');
          });
        }
      });
    }
  }

  Future<void> _runWizard({
    required String brand,
    required String model,
    required List<IrFamily> candidates,
  }) async {
    final session = WizardSession(candidates);
    final nameController = TextEditingController(text: '$brand $model'.trim());
    var sent = false;
    final winner = await showDialog<IrFamily>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setLocal) {
            final current = session.current;
            return AlertDialog(
              title: Text(t('wizardTitle')),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$brand $model',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(t('wizardBody')),
                    const SizedBox(height: 12),
                    if (current != null) ...[
                      Text(
                        '${t('candidateOf')} ${session.index + 1}/${session.candidates.length}: ${current.label}',
                      ),
                      const SizedBox(height: 8),
                      FilledButton.icon(
                        onPressed: () async {
                          await _sendFamily(
                            current,
                            const AcState(
                              power: true,
                              mode: AcMode.cool,
                              temperature: 23,
                            ),
                          );
                          setLocal(() => sent = true);
                        },
                        icon: const Icon(Icons.sensors),
                        label: Text(t('sendTest')),
                      ),
                    ] else
                      Text(t('noneResponded')),
                    if (_status.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(_status),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: Text(t('cancel')),
                ),
                if (current != null) ...[
                  TextButton(
                    onPressed: session.index == 0
                        ? null
                        : () => setLocal(() {
                            session.back();
                            sent = false;
                          }),
                    child: Text(t('back')),
                  ),
                  TextButton(
                    onPressed: () => setLocal(() {
                      session.skip();
                      sent = false;
                    }),
                    child: Text(t('skip')),
                  ),
                  TextButton(
                    onPressed: !sent
                        ? null
                        : () => setLocal(() {
                            session.answer(false);
                            sent = false;
                          }),
                    child: Text(t('notResponded')),
                  ),
                  FilledButton(
                    onPressed: !sent
                        ? null
                        : () {
                            session.answer(true);
                            Navigator.pop(dialogContext, current);
                          },
                    child: Text(t('responded')),
                  ),
                ],
              ],
            );
          },
        );
      },
    );
    if (winner == null || !mounted) return;
    // 0 = cancelar, 1 = solo perfil, 2 = guardar como favorito.
    final saveChoice = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t('saveProfile')),
        content: TextField(
          controller: nameController,
          decoration: InputDecoration(labelText: t('favoriteName')),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, 0),
            child: Text(t('cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, 1),
            child: Text(t('saveProfileOnly')),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.pop(context, 2),
            icon: const Icon(Icons.star),
            label: Text('${t('saveFavorite')} ($_favoriteCount/$maxFavorites)'),
          ),
        ],
      ),
    );
    final history = [
      for (final e in session.results.entries)
        TestRecord(
          family: e.key,
          responded: e.value,
          atIso: DateTime.now().toIso8601String(),
        ),
    ];
    final profile = AcProfile(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: nameController.text.trim().isEmpty
          ? '$brand $model'.trim()
          : nameController.text.trim(),
      brand: brand,
      model: model,
      family: winner,
      state: const AcState(power: true, mode: AcMode.cool, temperature: 23),
      history: history,
    );
    String? replaceId;
    if (saveChoice == 2 && _favoriteCount >= maxFavorites) {
      replaceId = await _pickReplacement();
      if (!mounted) return;
    }
    setState(() {
      _brand = brand;
      _model = model;
      _family = winner;
      _state = profile.state;
      if (saveChoice == 1 || saveChoice == 2) {
        _profiles = [..._profiles, profile];
        _activeProfileId = profile.id;
      }
      _tab = 0;
      _status = '${t('saved')}: ${winner.label}';
    });
    if (saveChoice == 2) {
      if (replaceId != null || _favoriteCount < maxFavorites) {
        final (next, _) = addFavorite(
          _profiles,
          profile.id,
          replaceId: replaceId,
        );
        setState(() {
          _profiles = next;
          _status =
              '${t('favoriteSaved')}: ${profile.name} ($_favoriteCount/$maxFavorites)';
        });
      } else {
        // Canceló el reemplazo: queda como perfil, nada se borró.
        setState(
          () => _status =
              '${t('favoritesFullTitle')} · ${t('saved')}: ${profile.name}',
        );
      }
    }
    await _persist();
  }

  int get _favoriteCount => favoritesOf(_profiles).length;

  /// Si Favoritos está lleno (10/10), pide elegir cuál reemplazar.
  /// Devuelve el id a reemplazar, o null si cancela (nada se borra).
  Future<String?> _pickReplacement() async {
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t('favoritesFullTitle')),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t('favoritesFullBody')),
                const SizedBox(height: 12),
                for (final fav in favoritesOf(_profiles))
                  ListTile(
                    leading: const Icon(Icons.star, color: _mustardDark),
                    title: Text(fav.name),
                    subtitle: Text(
                      '${fav.brand} ${fav.model} · ${fav.family.label}',
                    ),
                    trailing: Text(t('replaceThis')),
                    onTap: () => Navigator.pop(context, fav.id),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t('cancel')),
          ),
        ],
      ),
    );
  }

  /// Marca un perfil existente como favorito respetando el límite de 10.
  Future<bool> _markFavorite(String profileId) async {
    var (next, result) = addFavorite(_profiles, profileId);
    if (result == FavoriteAddResult.full) {
      final replaceId = await _pickReplacement();
      if (replaceId == null || !mounted) return false;
      (next, result) = addFavorite(_profiles, profileId, replaceId: replaceId);
    }
    if (result == FavoriteAddResult.added ||
        result == FavoriteAddResult.replaced ||
        result == FavoriteAddResult.alreadyFavorite) {
      setState(() {
        _profiles = next;
        _status =
            '${result == FavoriteAddResult.alreadyFavorite ? t('alreadyFavorite') : t('favoriteSaved')} ($_favoriteCount/$maxFavorites)';
      });
      await _persist();
      return true;
    }
    return false;
  }

  Future<void> _toggleFavorite(AcProfile profile) async {
    if (profile.favorite) {
      setState(() {
        _profiles = removeFavorite(_profiles, profile.id);
        _status = '${t('favoriteRemoved')} ($_favoriteCount/$maxFavorites)';
      });
      await _persist();
    } else {
      await _markFavorite(profile.id);
    }
  }

  /// Guardar favorito desde el control actual, con nombre editable.
  Future<void> _saveCurrentAsFavorite() async {
    final active = _profiles.where((p) => p.id == _activeProfileId).firstOrNull;
    if (active != null && active.favorite) {
      setState(() {
        _tab = 1;
        _status = '${t('alreadyFavorite')} ($_favoriteCount/$maxFavorites)';
      });
      return;
    }
    final nameController = TextEditingController(
      text: active?.name ?? '$_brand $_model'.trim(),
    );
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${t('addFavorite')} ($_favoriteCount/$maxFavorites)'),
        content: TextField(
          controller: nameController,
          autofocus: true,
          decoration: InputDecoration(labelText: t('favoriteName')),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(t('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(t('save')),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final name = nameController.text.trim().isEmpty
        ? '$_brand $_model'.trim()
        : nameController.text.trim();
    // Si está lleno, elegir reemplazo antes de crear/tocar nada.
    String? replaceId;
    if (active == null || !active.favorite) {
      if (_favoriteCount >= maxFavorites) {
        replaceId = await _pickReplacement();
        if (replaceId == null || !mounted) return;
      }
    }
    final profile =
        (active ??
                AcProfile(
                  id: DateTime.now().microsecondsSinceEpoch.toString(),
                  name: name,
                  brand: _brand,
                  model: _model,
                  family: _family,
                  state: _state,
                ))
            .copyWith(
              name: name,
              brand: _brand,
              model: _model,
              family: _family,
              state: _state,
            );
    setState(() {
      final i = _profiles.indexWhere((p) => p.id == profile.id);
      _profiles = i >= 0
          ? ([..._profiles]..[i] = profile)
          : [..._profiles, profile];
      _activeProfileId = profile.id;
    });
    final (next, result) = addFavorite(
      _profiles,
      profile.id,
      replaceId: replaceId,
    );
    setState(() {
      _profiles = next;
      _tab = 1;
      _status = '${t('favoriteSaved')}: $name ($_favoriteCount/$maxFavorites)';
    });
    await _persist();
  }

  void _openProfile(AcProfile profile) {
    setState(() {
      _activeProfileId = profile.id;
      _brand = profile.brand;
      _model = profile.model;
      _family = profile.family;
      _state = profile.state;
      _tab = 0;
      _status = '${t('activeProfile')}: ${profile.name}';
    });
    _persist();
  }

  Future<void> _editProfile(AcProfile profile) async {
    final name = TextEditingController(text: profile.name);
    final brand = TextEditingController(text: profile.brand);
    final model = TextEditingController(text: profile.model);
    var family = profile.family;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setLocal) => AlertDialog(
          title: Text(t('edit')),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: name,
                  decoration: InputDecoration(labelText: t('profileName')),
                ),
                TextField(
                  controller: brand,
                  decoration: InputDecoration(labelText: t('brand')),
                ),
                TextField(
                  controller: model,
                  decoration: InputDecoration(labelText: t('model')),
                ),
                DropdownButton<IrFamily>(
                  value: family,
                  isExpanded: true,
                  items: [
                    for (final f in IrFamily.values)
                      DropdownMenuItem(value: f, child: Text(f.label)),
                  ],
                  onChanged: (v) => setLocal(() => family = v ?? family),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(t('cancel')),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(t('save')),
            ),
          ],
        ),
      ),
    );
    if (ok != true) return;
    setState(() {
      final i = _profiles.indexWhere((p) => p.id == profile.id);
      if (i >= 0) {
        _profiles[i] = profile.copyWith(
          name: name.text.trim(),
          brand: brand.text.trim(),
          model: model.text.trim(),
          family: family,
        );
        if (_activeProfileId == profile.id) {
          _brand = brand.text.trim();
          _model = model.text.trim();
          _family = family;
        }
      }
    });
    await _persist();
  }

  Future<void> _exportImport({required bool export}) async {
    final controller = TextEditingController(
      text: export ? encodeProfiles(_profiles) : '',
    );
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(export ? t('export') : t('import')),
        content: TextField(
          controller: controller,
          maxLines: 10,
          readOnly: export,
          decoration: InputDecoration(
            labelText: export ? 'JSON' : t('pasteJson'),
          ),
        ),
        actions: [
          if (export)
            TextButton(
              onPressed: () =>
                  Clipboard.setData(ClipboardData(text: controller.text)),
              child: const Text('Copiar'),
            ),
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(t('cancel')),
          ),
          if (!export)
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(t('import')),
            ),
        ],
      ),
    );
    if (!export && ok == true) {
      final imported = decodeProfiles(controller.text);
      setState(() {
        final ids = _profiles.map((p) => p.id).toSet();
        _profiles = normalizeFavorites([
          ..._profiles,
          for (final p in imported)
            if (!ids.contains(p.id)) p,
        ]);
        _status = '${t('import')}: ${imported.length}';
      });
      await _persist();
    }
  }

  String get _modeLabel => switch (_state.mode) {
    AcMode.auto => t('auto'),
    AcMode.cool => t('cool'),
    AcMode.dry => t('dry'),
    AcMode.fan => t('fanOnly'),
    AcMode.heat => t('heat'),
  };

  String get _fanLabel => switch (_state.fan) {
    FanSpeed.auto => t('auto'),
    FanSpeed.low => t('low'),
    FanSpeed.medium => t('medium'),
    FanSpeed.high => t('high'),
  };

  Widget _controlTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: _mint,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                const VintageLogo(size: 76),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'MINUSCONTROL',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          letterSpacing: .6,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(t('tagline')),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (_hasIr == false && !_useEsp32)
          Card(
            color: const Color(0xFFF9DEDC),
            child: ListTile(
              leading: const Icon(Icons.sensors_off, color: Color(0xFFB3261E)),
              title: Text(t('noIrTitle')),
              subtitle: Text(t('noIrBody')),
            ),
          ),
        if (_simulation)
          Card(
            child: ListTile(
              leading: const Icon(Icons.science, color: _accent),
              title: Text(t('simulation')),
            ),
          ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                BrandBadge(brand: _brand, size: 54),
                const SizedBox(height: 8),
                Text(
                  '$_brand $_model · ${_family.label}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                Text(
                  _state.power ? '${_state.temperature}°C' : t('off'),
                  style: const TextStyle(
                    fontSize: 64,
                    fontWeight: FontWeight.bold,
                    color: _petrol,
                  ),
                ),
                Text(
                  _state.power
                      ? '$_modeLabel · ${t('fan')} $_fanLabel'
                            '${_state.swing ? ' · Swing' : ''}'
                            '${_state.turbo ? ' · Turbo' : ''}'
                            '${_state.sleep ? ' · Sleep' : ''}'
                            '${_timerEnds != null ? ' · ${_timerEnds!.hour.toString().padLeft(2, '0')}:${_timerEnds!.minute.toString().padLeft(2, '0')}' : ''}'
                      : t('turnOn'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Builder(
          builder: (context) {
            final active = _profiles
                .where((p) => p.id == _activeProfileId)
                .firstOrNull;
            final isFav = active?.favorite == true;
            return OutlinedButton.icon(
              onPressed: _saveCurrentAsFavorite,
              icon: Icon(
                isFav ? Icons.star : Icons.star_border,
                color: _mustardDark,
              ),
              label: Text(
                isFav
                    ? '${t('alreadyFavorite')} ($_favoriteCount/$maxFavorites)'
                    : '${t('addFavorite')} ($_favoriteCount/$maxFavorites)',
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FilledButton.icon(
              onPressed: () => _update(_state.copyWith(power: !_state.power)),
              icon: const Icon(Icons.power_settings_new),
              label: Text(_state.power ? t('turnOff') : t('turnOn')),
            ),
            const SizedBox(width: 20),
            IconButton.filledTonal(
              iconSize: 36,
              onPressed: () =>
                  _update(_state.copyWith(temperature: _state.temperature - 1)),
              icon: const Icon(Icons.remove),
            ),
            const SizedBox(width: 8),
            IconButton.filledTonal(
              iconSize: 36,
              onPressed: () =>
                  _update(_state.copyWith(temperature: _state.temperature + 1)),
              icon: const Icon(Icons.add),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(t('mode'), style: const TextStyle(fontWeight: FontWeight.bold)),
        Wrap(
          spacing: 8,
          children: [
            for (final (mode, label, icon) in [
              (AcMode.auto, t('auto'), Icons.autorenew),
              (AcMode.cool, t('cool'), Icons.ac_unit),
              (AcMode.heat, t('heat'), Icons.local_fire_department),
              (AcMode.dry, t('dry'), Icons.water_drop_outlined),
              (AcMode.fan, t('fanOnly'), Icons.air),
            ])
              ChoiceChip(
                avatar: Icon(icon, size: 18),
                label: Text(label),
                selected: _state.mode == mode,
                onSelected: (_) =>
                    _update(_state.copyWith(mode: mode, power: true)),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Text(t('fan'), style: const TextStyle(fontWeight: FontWeight.bold)),
        Wrap(
          spacing: 8,
          children: [
            for (final (fan, label) in [
              (FanSpeed.auto, t('auto')),
              (FanSpeed.low, t('low')),
              (FanSpeed.medium, t('medium')),
              (FanSpeed.high, t('high')),
            ])
              ChoiceChip(
                label: Text(label),
                selected: _state.fan == fan,
                onSelected: (_) =>
                    _update(_state.copyWith(fan: fan, power: true)),
              ),
          ],
        ),
        SwitchListTile(
          title: Text(t('swing')),
          value: _state.swing,
          onChanged: (v) => _update(_state.copyWith(swing: v)),
        ),
        SwitchListTile(
          title: Text(t('turbo')),
          value: _state.turbo,
          onChanged: (v) => _update(_state.copyWith(turbo: v)),
        ),
        SwitchListTile(
          title: Text(t('sleep')),
          value: _state.sleep,
          onChanged: (v) => _update(_state.copyWith(sleep: v)),
        ),
        SwitchListTile(
          title: Text(t('display')),
          value: _state.display,
          onChanged: (v) => _update(_state.copyWith(display: v)),
        ),
        const SizedBox(height: 8),
        Text(t('timer'), style: const TextStyle(fontWeight: FontWeight.bold)),
        Wrap(
          spacing: 8,
          children: [
            for (final minutes in [0, 30, 60, 120, 240, 480])
              ChoiceChip(
                label: Text(minutes == 0 ? t('noTimer') : '$minutes min'),
                selected: _timerMinutes == minutes,
                onSelected: (_) => _setTimer(minutes),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Text(_status),
      ],
    );
  }

  Widget _searchTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: _search,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: t('searchHint'),
              border: const OutlineInputBorder(),
            ),
            onChanged: (q) => setState(() => _results = searchCatalog(q)),
          ),
        ),
        ListTile(
          leading: const Icon(Icons.help_outline, color: _accent),
          title: Text(t('tryAll')),
          onTap: () => _runWizard(
            brand: _pt ? 'Genérico' : 'Genérico',
            model: '',
            candidates: IrFamily.values,
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: _results.length,
            itemBuilder: (context, i) {
              final entry = _results[i];
              final confidence = switch (entry.confidence) {
                Confidence.confirmed => t('confirmed'),
                Confidence.likely => t('likely'),
                Confidence.unknown => t('unknown'),
              };
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ListTile(
                      leading: BrandBadge(brand: entry.brand),
                      title: Text(
                        '${entry.brand} — ${entry.line}',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      subtitle: Text(
                        '${entry.models.join(', ')}\n${entry.candidates.length} ${t('candidates')}: ${entry.candidates.map((f) => f.label).join(' → ')}\n$confidence${entry.note.isEmpty ? '' : ' · ${entry.note}'}',
                      ),
                      isThreeLine: true,
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                      child: FilledButton.tonalIcon(
                        onPressed: () => _runWizard(
                          brand: entry.brand,
                          model: entry.line,
                          candidates: entry.candidates,
                        ),
                        icon: const Icon(Icons.settings_remote),
                        label: Text(t('testWizard')),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _favoritesTab() {
    final favs = favoritesOf(_profiles);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Row(
            children: [
              const Icon(Icons.star, color: _mustardDark),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${t('favorites')}  ${favs.length}/$maxFavorites',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(t('favoritesHint')),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: favs.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.star_border,
                          size: 56,
                          color: _mustardDark,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          t('noFavorites'),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(t('noFavoritesBody'), textAlign: TextAlign.center),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: () => setState(() => _tab = 2),
                          icon: const Icon(Icons.search),
                          label: Text(t('goSearch')),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  itemCount: favs.length,
                  itemBuilder: (context, i) {
                    final profile = favs[i];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      child: Column(
                        children: [
                          ListTile(
                            leading: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                BrandBadge(brand: profile.brand),
                                Positioned(
                                  right: -5,
                                  top: -5,
                                  child: CircleAvatar(
                                    radius: 11,
                                    backgroundColor: _mustard,
                                    foregroundColor: _ink,
                                    child: Text(
                                      '${i + 1}',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            title: Text(
                              profile.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              '${profile.brand} ${profile.model} · ${profile.family.label}\n'
                              '${profile.state.power ? '${profile.state.temperature}°C' : t('off')}',
                            ),
                            trailing: const Icon(
                              Icons.settings_remote,
                              color: _accent,
                            ),
                            onTap: () => _openProfile(profile),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.arrow_upward),
                                tooltip: t('moveUp'),
                                onPressed: i == 0
                                    ? null
                                    : () async {
                                        setState(
                                          () => _profiles = moveFavorite(
                                            _profiles,
                                            profile.id,
                                            -1,
                                          ),
                                        );
                                        await _persist();
                                      },
                              ),
                              IconButton(
                                icon: const Icon(Icons.arrow_downward),
                                tooltip: t('moveDown'),
                                onPressed: i == favs.length - 1
                                    ? null
                                    : () async {
                                        setState(
                                          () => _profiles = moveFavorite(
                                            _profiles,
                                            profile.id,
                                            1,
                                          ),
                                        );
                                        await _persist();
                                      },
                              ),
                              IconButton(
                                icon: const Icon(Icons.edit),
                                tooltip: t('edit'),
                                onPressed: () => _editProfile(profile),
                              ),
                              TextButton.icon(
                                icon: const Icon(Icons.star),
                                label: Text(t('removeFavorite')),
                                onPressed: () => _toggleFavorite(profile),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
        if (_status.isNotEmpty)
          Padding(padding: const EdgeInsets.all(12), child: Text(_status)),
      ],
    );
  }

  Widget _profilesTab() {
    final favOrder = {
      for (final f in favoritesOf(_profiles)) f.id: f.favoriteOrder,
    };
    final sorted = [..._profiles]
      ..sort((a, b) {
        final af = favOrder[a.id], bf = favOrder[b.id];
        if (af != null && bf != null) return af.compareTo(bf);
        if (af != null) return -1;
        if (bf != null) return 1;
        return 0;
      });
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton.icon(
              onPressed: () => _exportImport(export: true),
              icon: const Icon(Icons.upload),
              label: Text(t('export')),
            ),
            TextButton.icon(
              onPressed: () => _exportImport(export: false),
              icon: const Icon(Icons.download),
              label: Text(t('import')),
            ),
          ],
        ),
        Expanded(
          child: sorted.isEmpty
              ? Center(child: Text(t('noProfiles')))
              : ListView.builder(
                  itemCount: sorted.length,
                  itemBuilder: (context, i) {
                    final profile = sorted[i];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      child: ListTile(
                        leading: BrandBadge(brand: profile.brand),
                        title: Text(profile.name),
                        subtitle: Text(
                          '${profile.brand} ${profile.model} · ${profile.family.label}'
                          '${profile.history.isEmpty ? '' : '\n${t('history')}: ${profile.history.map((h) => '${h.family.label}=${h.responded ? 'OK' : 'X'}').join(', ')}'}',
                        ),
                        isThreeLine: profile.history.isNotEmpty,
                        trailing: Wrap(
                          children: [
                            IconButton(
                              icon: Icon(
                                profile.favorite
                                    ? Icons.star
                                    : Icons.star_border,
                                color: _mustardDark,
                              ),
                              onPressed: () => _toggleFavorite(profile),
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit),
                              tooltip: t('edit'),
                              onPressed: () => _editProfile(profile),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline),
                              tooltip: t('delete'),
                              onPressed: () async {
                                setState(
                                  () => _profiles = normalizeFavorites(
                                    _profiles
                                        .where((p) => p.id != profile.id)
                                        .toList(),
                                  ),
                                );
                                await _persist();
                              },
                            ),
                          ],
                        ),
                        onTap: () => _openProfile(profile),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _settingsTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          t('language'),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Español'),
              selected: !_pt,
              onSelected: (_) {
                setState(() => _pt = false);
                _persist();
              },
            ),
            ChoiceChip(
              label: const Text('Português'),
              selected: _pt,
              onSelected: (_) {
                setState(() => _pt = true);
                _persist();
              },
            ),
          ],
        ),
        SwitchListTile(
          title: Text(t('simulation')),
          value: _simulation,
          onChanged: (v) {
            setState(() => _simulation = v);
            _persist();
          },
        ),
        const Divider(),
        Text(t('esp32'), style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(t('esp32Body')),
        TextField(
          controller: _espUrl,
          decoration: InputDecoration(labelText: t('esp32Url')),
          onChanged: (_) => _persist(),
        ),
        SwitchListTile(
          title: Text(t('useEsp32')),
          value: _useEsp32,
          onChanged: (v) {
            setState(() => _useEsp32 = v);
            _persist();
          },
        ),
        const Divider(),
        Text(
          t('coverage'),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        Text(t('coverageBody')),
        const SizedBox(height: 8),
        Text(
          '${catalog.length} ${_pt ? 'linhas no catálogo' : 'líneas en el catálogo'} · ${IrFamily.values.length} ${_pt ? 'famílias IR' : 'familias IR'}',
        ),
        const SizedBox(height: 16),
        Text(_status),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.only(left: 10),
          child: VintageLogo(size: 42, showName: false),
        ),
        titleSpacing: 8,
        title: const Text('MinusControl'),
        actions: [
          Icon(
            _hasIr == true ? Icons.sensors : Icons.sensors_off,
            color: _hasIr == true ? _accent : Colors.redAccent,
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: switch (_tab) {
        0 => _controlTab(),
        1 => _favoritesTab(),
        2 => _searchTab(),
        3 => _profilesTab(),
        _ => _settingsTab(),
      },
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.settings_remote),
            label: t('control'),
          ),
          NavigationDestination(
            icon: Badge(
              label: Text('$_favoriteCount/$maxFavorites'),
              child: const Icon(Icons.star),
            ),
            label: t('favorites'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.search),
            label: t('search'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.folder_shared),
            label: t('profiles'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings),
            label: t('settings'),
          ),
        ],
      ),
    );
  }
}

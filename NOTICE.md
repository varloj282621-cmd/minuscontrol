# NOTICE — atribuições e licenças de terceiros

MinusControl é distribuído sob **GPL-3.0-or-later** (ver `LICENSE` e
`LICENSES/GPL-3.0-or-later.txt`).
Copyright (C) 2026 Carlos Vera / Grupo Associar.

## Especificações de protocolos IR

As famílias de protocolo em `lib/ir_protocols.dart` são uma
**reimplementação original em Dart** a partir de especificações públicas:

- **IRremoteESP8266** (https://github.com/crankyoldgit/IRremoteESP8266),
  licença **LGPL-2.1-or-later** — tempos, checksums e layouts de bits das
  famílias Electra/AUX, Gree, Kelvinator, Midea, Coolix, LG, Samsung,
  Daikin, Fujitsu, Panasonic, Toshiba, TCL, York, Whirlpool, Carrier,
  Hitachi, Mitsubishi, Haier, Sharp e Kelon. Texto da licença em
  `LICENSES/LGPL-2.1-or-later.txt`.
- **ESPHome / HeatpumpIR** — família ZH/LT-01.
- **SmartIR** — evidência de que Elgin antigo (HVQI..B2FB) usa a família
  Midea de 48 bits.

Nenhum código-fonte desses projetos foi copiado; os valores de protocolo
são fatos de interoperabilidade reimplementados e testados neste repo.
Se algum trecho for considerado obra derivada do IRremoteESP8266, ele é
distribuído sob LGPL-2.1-or-later, compatível com a GPL-3.0-or-later do
conjunto.

## Framework e dependências

- **Flutter** e **Dart** — BSD-3-Clause (Google).
- **material_ui** e dependências transitivas do `pubspec.lock` — licenças
  livres declaradas em cada pacote no pub.dev (BSD/MIT/Apache-2.0).
- **AndroidX** (via Flutter/Gradle) — Apache-2.0.
- Sem Firebase, sem Google Play Services, sem SDKs de anúncios ou
  analytics/rastreamento.

## Assets

- Logo vintage, ícone e selos de marca com iniciais: arte original criada
  para o MinusControl, sob GPL-3.0-or-later junto com o projeto. Os selos
  usam só iniciais e faixas retrô; **não** reproduzem logotipos de
  fabricantes.
- Nomes de marcas citados no catálogo e na documentação servem apenas para
  indicar compatibilidade. MinusControl não é afiliado, endossado ou
  patrocinado por nenhum fabricante citado.

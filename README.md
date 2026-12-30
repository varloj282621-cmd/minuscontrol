# MinusControl

![Licença: GPL-3.0-or-later](https://img.shields.io/badge/licen%C3%A7a-GPL--3.0--or--later-blue)
![Versão: 2.2.0](https://img.shields.io/badge/vers%C3%A3o-2.2.0-green)
![Plataforma: Android](https://img.shields.io/badge/plataforma-Android-brightgreen)
![F-Droid: em preparação](https://img.shields.io/badge/F--Droid-em%20prepara%C3%A7%C3%A3o-orange)

Controle remoto infravermelho universal para ar-condicionado, feito para
técnicos de refrigeração e climatização. Busca por marca/modelo, assistente
de compatibilidade que testa famílias de protocolo IR uma a uma
("respondeu / não respondeu, próximo") e guarda o perfil ideal por
cliente/sala, com área de favoritos para até 10 equipamentos.

**English:** universal infrared remote for air conditioners, built for HVAC
technicians. Search by brand/model, run the compatibility wizard that tries
IR protocol families one by one, and save the working profile per
client/room, with up to 10 favorites.

**Español:** control remoto infrarrojo universal para aire acondicionado,
pensado para técnicos HVAC. Busca por marca/modelo, asistente de
compatibilidad que prueba familias de protocolo IR una a una y guarda el
perfil ideal por cliente/sala, con favoritos para hasta 10 equipos.

![MinusControl](assets/branding/MinusControl-logo-vintage.png)

## Capturas

| Controle | Favoritos | Busca por modelo |
|---|---|---|
| ![Controle](docs/screenshots/1-controle.png) | ![Favoritos](docs/screenshots/2-favoritos.png) | ![Busca](docs/screenshots/3-busca.png) |

## Estado / Status / Estado

- Versão atual: **2.2.0** (versionCode 4), tema claro vintage.
- **Prova real em 2026-12-29:** Carlos testou em equipamentos **Midea,
  Carrier, Elgin e Agratto** e confirmou que funcionou nos quatro. Os
  modelos exatos e as famílias que responderam ainda não foram registrados;
  isso **não** significa que todos os modelos dessas marcas, nem todas as
  famílias do catálogo, estejam provados.
- A compatibilidade é por **família de protocolo IR**, não por modelo
  exato. Marcas são citadas apenas para indicar compatibilidade; o
  MinusControl não é afiliado a nenhum fabricante.
- Philco, Britânia, HQ e Ventisol estão no catálogo **sem código
  confirmado**: a app só sugere uma ordem de teste de famílias comuns.

## Funções

- 21 famílias IR implementadas (Electra/AUX, ZH/LT-01, Gree, Kelvinator,
  Midea, Coolix, LG, Samsung, Daikin ARC, Fujitsu, Panasonic, Toshiba,
  TCL112, York, Whirlpool/DG11, Carrier64, Hitachi344, Mitsubishi, Haier,
  Sharp, Kelon/Hisense-AUX) e catálogo offline de marcas vendidas no Brasil.
- Busca sem acentos/espaços ("elgin eco inverter", "ELGINHWFI").
- Assistente de compatibilidade com candidatos ordenados; guardar perfil
  por cliente/sala; favoritos até 10 com substituir/cancelar no 11º.
- Controle conforme a família: power, temperatura, frio/calor/auto/seco/
  ventilador, fan, swing, turbo, sleep, display.
- Detecção de emissor IR; sem emissor, modo simulação e ponte opcional
  ESP32 Wi-Fi na rede local (HTTP POST `/ir`, ainda não provada em hardware).
- Espanhol/português, botões grandes para uso em campo.

## Limites honestos

- Telefone sem emissor IR não comanda o aparelho (simulação/ESP32).
- Aprendizado IR é impossível sem receptor no telefone.
- Famílias com toggle podem exigir prova no aparelho concreto.
- Timer não incluído nesta versão.

## Privacidade

Sem contas, sem anúncios, sem analytics, sem rastreamento. Perfis e
favoritos ficam no aparelho. A única rede é a ponte ESP32 opcional, na rede
local, para o endereço que o próprio usuário digitar. Ver
[PRIVACY.md](PRIVACY.md).

## Compilar

Requer Flutter estável (Dart 3.14+). Ver [BUILDING.md](BUILDING.md).

```sh
flutter pub get
flutter test
flutter build apk --release
```

## Licença

GPL-3.0-or-later. Ver [LICENSE](LICENSE) e [NOTICE.md](NOTICE.md) para as
atribuições das especificações IR e dos assets.

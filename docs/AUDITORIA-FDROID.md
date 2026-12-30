# Auditoria para F-Droid — MinusControl v2.2.0

Data: 2026-12-29. Escopo: fonte em `controle-agratto/` v2.2.0 e este kit
limpo `minuscontrol-fdroid/`. Nada foi publicado ou submetido.

## Achado principal (corrigido no kit)

A fonte original **não tinha projeto Gradle padrão**: só manifesto,
recursos e `MainActivity.java`, compilados por um script manual que
baixava AARs/JARs pré-compilados do Google Maven e assinava com keystore
de debug local. Isso **não** é compilável pelo F-Droid.

Correção neste kit: projeto Flutter Android padrão gerado com
`flutter create --platforms=android` (mesmo applicationId
`app.controleagratto.controle_agratto`), código/recursos/ícones originais
copiados, permissões IR/internet no manifesto, script manual **excluído**
do repositório público. Build padrão: `flutter build apk --release`.

## Dependências e serviços

- Direta: só `material_ui` (+ Flutter SDK). Transitivas no
  `pubspec.lock` são pacotes livres do pub.dev (BSD/MIT/Apache-2.0).
- **Sem** Firebase, Google Play Services, Crashlytics, anúncios,
  analytics ou rastreamento no código da app.
- Rede: apenas `HttpClient` para a ponte ESP32 opcional no endereço local
  digitado pelo usuário (padrão `http://192.168.4.1`). Sem endpoints
  próprios, sem chaves de API.
- Permissões: `TRANSMIT_IR`, `INTERNET`; feature `consumerir` opcional.
- AndroidX entra via Flutter/Gradle (Apache-2.0), como em qualquer app
  Flutter aceito no F-Droid.

## Licenças e assets

- App: **GPL-3.0-or-later** (`LICENSE`, cabeçalhos SPDX nos fontes).
- Protocolos IR: reimplementação original em Dart a partir de
  especificações públicas do IRremoteESP8266 (LGPL-2.1-or-later),
  ESPHome/HeatpumpIR (ZH/LT-01) e evidência SmartIR. Ver `NOTICE.md`.
- Logo/ícone/selos vintage: arte original do projeto; selos só com
  iniciais, sem logotipos de fabricantes.
- Marcas citadas só para compatibilidade, com aviso de não afiliação no
  README e nas descrições da loja.

## Segredos e binários

- Scan de padrões de segredo (chaves, tokens, senhas, keystores) na fonte
  limpa: nenhum achado além de nomes de variáveis comuns; ver relatório
  final do kit.
- Sem APKs, caches, `local.properties` nem keystores no kit.
  `.gitignore` bloqueia `*.keystore`, `*.jks`, `key.properties`, `.env*`,
  `*.apk`, `*.aab`.
- Binário restante: `android/gradle/wrapper/gradle-wrapper.jar`, padrão de
  projetos Flutter/Gradle (o F-Droid lida com ele via receita Flutter).

## Prova real registrada

2026-12-29: Carlos testou em equipamentos **Midea, Carrier, Elgin e
Agratto** e confirmou que funcionou nos quatro. Modelos exatos e famílias
que responderam ainda não registrados — não generalizar para todos os
modelos/famílias. Registrado no README, descrições Fastlane e notas de
release.

## Riscos de aceitação no F-Droid

1. **Histórico do projeto**: o F-Droid prefere apps com desenvolvimento
   público contínuo; repo novo com uma única tag pode gerar perguntas.
   Mitigação: publicar no GitHub primeiro, manter commits/tags e relatos
   de prova real.
2. **Application ID**: `app.controleagratto.controle_agratto` não segue um
   domínio próprio e cita uma marca. Trocar antes da primeira publicação
   é a hora certa, mas quebra atualização direta dos APKs atuais e exige
   migrar perfis (export/import JSON existe). Decisão de Carlos; o kit
   mantém o ID atual.
3. **Versão do Flutter**: a receita fixa Flutter 3.50.3 (a usada no kit).
   Se o buildserver não tiver essa tag no srclib, ajustar para a estável
   mais próxima que compile e retestar.
4. **Assinatura**: F-Droid compila e assina com a chave dele; não instala
   por cima dos APKs atuais sem desinstalar.
5. **Marcas no catálogo**: descrições já trazem aviso de não afiliação e
   compatibilidade por família; manter assim.
6. **Ponte ESP32 sem prova em hardware** e famílias sem prova real:
   declarados honestamente; não prometer além disso na ficha.

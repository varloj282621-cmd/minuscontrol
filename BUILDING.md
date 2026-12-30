# Compilar o MinusControl

Projeto Flutter Android padrão (Gradle), sem scripts manuais de
empacotamento e sem binários pré-compilados no repositório além do
`gradle-wrapper.jar` padrão do Flutter/Gradle.

## Requisitos

- Flutter estável com Dart 3.14 ou superior (a versão usada no kit é a
  3.50.3; o `pubspec.yaml` pede `sdk: ^3.14.3`).
- Android SDK com a plataforma que o Flutter indicar.

## Passos

```sh
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

O APK sai em `build/app/outputs/flutter-apk/app-release.apk`.

## Assinatura

Nenhuma keystore de release fica neste repositório. Builds locais de
release usam a chave de debug do Android. A versão do F-Droid é compilada
e assinada pelo F-Droid a partir do código-fonte público; por isso ela
pode não instalar por cima de APKs assinados com outra chave sem
desinstalar antes (os perfis exportados em JSON podem ser reimportados).

## Application ID

`app.controleagratto.controle_agratto` — mantido dos builds originais para
preservar instalação/dados de quem já usa. Trocar antes da primeira
publicação é possível, mas quebra atualização direta e exige migrar
perfis; ver `docs/FDROID-CHECKLIST.md`.

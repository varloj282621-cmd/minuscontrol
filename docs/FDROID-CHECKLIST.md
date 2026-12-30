# Checklist de publicação — GitHub + F-Droid

Nada foi publicado ainda. Passos na ordem, com o que depende de Carlos
marcado com **[Carlos]**.

## Antes de publicar

- [ ] **[Carlos]** Confirmar conta GitHub e autorizar repositório público
      (nome sugerido: `minuscontrol`).
- [ ] **[Carlos]** Confirmar nome de autor público (Carlos Vera / Grupo
      Associar) e e-mail público para a ficha do F-Droid.
- [ ] **[Carlos]** Decidir application ID: manter
      `app.controleagratto.controle_agratto` (preserva instalação/dados)
      ou trocar agora, antes da primeira publicação (quebra atualização
      direta; perfis migram por export/import JSON).
- [ ] **[Carlos]** Passar modelos exatos e famílias que responderam nos
      testes Midea/Carrier/Elgin/Agratto de 2026-12-29, para registrar no
      README/catálogo.
- [ ] Revisar README, PRIVACY.md e descrições Fastlane.

## GitHub

- [ ] Criar repo público e enviar este kit como commit inicial.
- [ ] Tag `v2.2.0` no commit da release.
- [ ] Criar release v2.2.0 com as notas de `docs/GITHUB-RELEASE-v2.2.0.md`
      e assets: APK assinado atual, ZIP da fonte e `SHA256SUMS.txt`
      (ver `docs/github-release/`).
- [ ] Ativar Issues para relatos de prova real.

## F-Droid

- [ ] Preencher os `REPLACE_ME` em
      `fdroid/app.controleagratto.controle_agratto.yml`: dono/repo, e-mail
      público e hash completo do commit da tag `v2.2.0`.
- [ ] (Opcional, recomendado) Abrir RFP/issue de inclusão no fdroiddata
      antes do MR.
- [ ] Fork do `fdroiddata`, copiar o YAML para
      `metadata/app.controleagratto.controle_agratto.yml`, rodar
      `fdroid lint` e, se possível, `fdroid build` local.
- [ ] Abrir merge request "New App: app.controleagratto.controle_agratto"
      e responder à revisão (licença, build Flutter, marcas).
- [ ] Após merge, aguardar buildserver compilar/assinar e publicar.
- [ ] Novas versões: bump no `pubspec.yaml`, changelog Fastlane do novo
      versionCode, tag `vX.Y.Z` — AutoUpdateMode/UpdateCheckMode cuidam
      do resto.

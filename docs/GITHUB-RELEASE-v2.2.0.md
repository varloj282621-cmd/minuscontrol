# MinusControl v2.2.0

Controle remoto infravermelho universal para ar-condicionado, para
técnicos HVAC. Busca por marca/modelo, assistente de compatibilidade que
testa famílias de protocolo IR uma a uma e guarda o perfil ideal por
cliente/sala, com favoritos para até 10 equipamentos.

## Novidades

- Tema claro vintage (fundo creme, acentos retrô) e logo original novo.
- Área de favoritos: até 10, contador x/10, editar/reordenar/remover e
  aviso com substituir/cancelar ao tentar salvar o 11º.
- Catálogo offline de marcas vendidas no Brasil e 21 famílias IR.
- Espanhol/português, botões grandes para campo.

## Prova real

Em **2026-12-29** o MinusControl foi testado em equipamentos **Midea,
Carrier, Elgin e Agratto** e funcionou nos quatro. Os modelos exatos e as
famílias que responderam ainda serão registrados — compatibilidade é por
família de protocolo, não garantia para todos os modelos. Relatos com
marca/modelo/controle original/família são bem-vindos nas Issues.

## Instalação

1. Baixe `MinusControl-v2.2.0.apk` desta release e confira o SHA-256 em
   `SHA256SUMS.txt`.
2. Instale no Android (pode ser preciso permitir instalação pelo
   navegador/arquivos). Instala por cima das versões 2.x anteriores
   mantendo perfis e favoritos.
3. Para comandar o aparelho, o telefone precisa de **emissor
   infravermelho**. Sem emissor, a app entra em modo simulação e oferece
   a ponte opcional ESP32 na rede local (ainda não provada em hardware).
4. Primeira prova sugerida: busque a marca/modelo, rode o assistente de
   compatibilidade apontando para a evaporadora e confirme qual família
   respondeu; salve como favorito com nome cliente/sala.

## Assets desta release

- `MinusControl-v2.2.0.apk` — APK assinado (mesma chave das versões 2.x).
- `minuscontrol-v2.2.0-fonte.zip` — código-fonte completo (GPL-3.0-or-later).
- `SHA256SUMS.txt` — checksums dos dois arquivos.

## Privacidade e licença

Sem contas, anúncios ou rastreamento; perfis ficam no aparelho.
GPL-3.0-or-later. Marcas citadas apenas para compatibilidade, sem
afiliação com fabricantes.

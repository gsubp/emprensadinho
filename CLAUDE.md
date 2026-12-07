# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

**Emprensadinho** (projeto pessoal, uso com amigos): app Android em Flutter do jogo de roda do número secreto. O número
fica entre 1 e 50, e cada palpite fecha a faixa até alguém tocar nele. Tem os modos Sortear e Escolher, e um intervalo
a cada 3 rodadas por jogador. Não vai para a Play Store: cada tag `v*` publica um APK assinado no GitHub Releases.
Design: `docs/superpowers/specs/2026-12-07-emprensadinho-design.md`; plano: `docs/superpowers/plans/2026-12-07-emprensadinho.md`.

## Comandos

Flutter **3.41.4** em `~/flutter/bin`: rode `export PATH="$HOME/flutter/bin:$PATH"` antes.

```bash
flutter test                                   # tudo
flutter test test/regras_test.dart -n "achou"  # um teste
flutter analyze                                # precisa dar "No issues found!"
flutter build apk --debug                      # APK em build/app/outputs/flutter-apk/
```

## Arquitetura (o que atravessa arquivos)

- **`lib/jogo/` é puro:** regras da rodada e contas do intervalo, sem Flutter, sem relógio e sem aleatoriedade
  própria. Tudo é testado em `test/*_test.dart`. Uma jogada inválida devolve o mesmo objeto (`identical`), e é isso
  que faz o toque duplo contar um palpite só.
- **Telas são `StatefulWidget`**, sem Provider, Riverpod, Bloc ou biblioteca de rota. Elas recebem um `Ambiente`
  (preferências, efeitos, `Random` e relógio), que os testes trocam por `Efeitos.silencioso()`, `Fixo(n)` (de
  `test/apoio.dart`) e um relógio falso.
- **Dependências:** só `shared_preferences` e `audioplayers`. A vibração usa `HapticFeedback`, e os ícones são os
  Material do Flutter.
- **Textos da tela estão fixados nos testes:** mudar uma frase pede mudar o teste junto. Identificadores do domínio
  e textos ficam em português.
- **Conteúdo próprio:** nenhuma frase, som, paleta, fonte ou ícone de outro app do mesmo jogo. Só o `derrota.mp3` vem
  de fora, escolhido pelo usuário.
- **Medidas:** alvos de toque com pelo menos 48 dp, e tudo cabendo em 360 × 640 dp.

## Versionamento

Git flow (`main` = versão publicada, `develop` = integração, prefixos `feature/`, `bugfix/`, `release/`, `hotfix/`,
tags `v*`). Cada mudança vai num branch do git flow, com PR para `develop` via `gh pr create -R gsubp/emprensadinho`.
Use sempre o nome qualificado, porque a conta também é membro de uma organização da empresa. A descrição do PR é em
português (O que foi feito / Por quê / Como testar). Commits em português no formato `tipo: descrição`. Remote via SSH
(`git@github.com:gsubp/emprensadinho.git`).

**O repositório é público.** Chave de assinatura, senha, `android/key.properties`, `ANALISE-ZERO-A-CINQUENTA.md`,
`.remember/`, `.playwright-mcp/`, `.github/modernize/` e `.superpowers/` nunca entram no git (estão no `.gitignore`).
Confira o `git status` antes de cada commit.

## Release (APK no GitHub Releases)

- `git flow release start X.Y.Z`, ajustar `version: X.Y.Z+N` no `pubspec.yaml` e `git flow release finish`, depois
  `git push origin main develop --tags`. A tag `vX.Y.Z` dispara `.github/workflows/release.yml`: análise, testes,
  APK assinado e um release com `emprensadinho-vX.Y.Z.apk`.
- O `versionCode` é `X*10000 + Y*100 + Z`. Ele só pode subir, senão o Android recusa instalar por cima.
- **Chave de assinatura:** `~/.android/emprensadinho-release.jks`, com a senha em `~/.android/emprensadinho-release.senha`
  (alias `emprensadinho`). O build local lê `android/key.properties`; sem ele, o release sai com a chave de debug e o
  Gradle avisa. No CI, os secrets `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS` e
  `ANDROID_KEY_PASSWORD` fazem esse papel.
- **O backup da chave e da senha é responsabilidade do usuário.** Sem eles, nenhuma versão nova instala por cima da que
  está nos celulares dos amigos.

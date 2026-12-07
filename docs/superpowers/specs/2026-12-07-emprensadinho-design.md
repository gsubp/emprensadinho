# Emprensadinho: design

Data: 07/12/2026.
- **Repositório:** `gsubp/emprensadinho`, **público** e na conta pessoal, nunca na org `cargozilla-ltda`.
- **Pasta local:** `~/projetos-pessoal/emprenssadinho`. O nome da pasta tem um "s" a mais e fica assim; o repositório e o app usam "Emprensadinho".

## Intenção

Jogo de roda do número secreto (o "imprensadinho") para o usuário jogar com os amigos. O celular passa de mão em mão,
cada um toca num número de 1 a 50, a faixa vai fechando e quem tocar no número secreto perde e paga a prenda. É de uso
pessoal: não tem Play Store, anúncio, analytics, conta nem internet. A cada versão sai um APK no GitHub Releases, que
os amigos baixam pelo link e instalam por cima da versão anterior.

O funcionamento é inspirado no app "Zero a Cinquenta" (`com.rotech.dezeroacinquenta`), analisado em
`ANALISE-ZERO-A-CINQUENTA.md`. A mecânica é a do jogo popular. **Nome, textos, sons, cores, fonte e ícone são nossos.**

A análise fica **só na pasta local, fora do repositório público**. Ela traz IDs de anúncio e código reconstruído de um
app comercial. *(Decisão de quem constrói.)*

Diferença pedida pelo usuário: o app pergunta quantos jogadores há e, a cada 3 rodadas por jogador, para o jogo para um
**intervalo** com contagem regressiva. O intervalo pode ser pulado, e a duração fica nas configurações.

## Metas (v1)

- **Jogadores:** ao abrir, o app pergunta quantos são, de 2 a 20. O padrão é o último valor usado (na primeira vez, 4).
- **Jogo:** faixa de 1 a 50, com os modos **Sortear** e **Escolher**. As regras exatas estão em "Regras do jogo".
- **Feedback:** som e vibração ao começar a rodada, a cada palpite e na derrota. Na derrota, o número secreto aparece
  grande.
- **Intervalo:** a cada `jogadores × 3` rodadas terminadas aparece uma tela com contagem regressiva, um botão para pular
  e um aviso sonoro com vibração quando o tempo acaba. Ao acabar, o app libera a volta ao jogo. A duração é
  configurável e o padrão é 5 minutos.
- **Configurações:** a duração do intervalo, de 1 a 30 minutos, fica guardada no aparelho.
- **Publicação:** cada tag `v*` gera, no GitHub Actions, um APK assinado anexado ao release da tag.

## Não-metas (v1)

- **Fora do escopo:** iOS, Play Store, anúncios, analytics, versão premium, login, nuvem e internet.
- **Jogo:** sem nome por jogador, indicação de "vez de quem", placar, histórico ou sugestão de prenda. A faixa fica fixa
  em 1 a 50.
- **Configurações:** só a duração do intervalo. Não há opção para mudar as 3 rodadas por jogador, nem para desligar som
  ou vibração.
- **Plataforma:** sem notificação do sistema e sem alarme quando o intervalo acaba com o app em segundo plano, fechado
  ou com a tela apagada pelo botão. Também não tem modo paisagem, layout de tablet nem outro idioma além do português.

## Anti-metas (falhou mesmo que "funcione")

- Copiar do Zero a Cinquenta nome, frase, som, paleta ou ícone.
- Uma versão nova que obriga o amigo a desinstalar a anterior, por chave de assinatura diferente ou `applicationId`
  trocado.
- Chave de assinatura, senha ou `key.properties` no git, num repositório **público**.
- Contagem do intervalo que erra depois de bloquear a tela ou sair do app.
- Palpite aceito fora da faixa ou depois do fim da rodada. Toque duplo que conta dois palpites.
- Superengenharia: gerenciador de estado (Provider, Riverpod ou Bloc), injeção de dependência, camadas
  "clean architecture", bibliotecas de UI, de formulário ou de rotas.

## Restrições

- **Ferramentas:** Flutter **3.41.4** (stable, em `~/flutter`), Dart 3.11.1. Só Android. `applicationId`
  `dev.gsubp.emprensadinho` (o mesmo padrão do Rancho, `dev.gsubp.rancho`) e nome exibido "Emprensadinho".
- **Normas do Rancho** (`lista-compras*/CLAUDE.md` e o design do Rancho):
  - Estado com `StatefulWidget`.
  - Regras de negócio em funções puras com testes unitários, mais um widget test do fluxo principal.
  - Mudar uma regra é mudar uma constante e o exemplo correspondente no teste.
  - Sorteio injetável, para que os testes sejam determinísticos.
  - Dependências mínimas.
  - Textos e identificadores do domínio em português.
  - Alvos de toque de pelo menos 48 dp, e tudo cabendo numa tela de 360 dp de largura.
- **Dependências permitidas:** `shared_preferences` (configurações e estado do intervalo) e `audioplayers` (sons). A
  vibração usa `HapticFeedback`, do próprio Flutter.
- **Fluxo de trabalho:** git flow (`main` = versão publicada, `develop` = integração, `feature/`, `release/`, `hotfix/`,
  tags `v*`) e remote SSH. Commits em português no formato `tipo: descrição`. PRs para `develop` com
  `gh pr create -R gsubp/emprensadinho`, sempre com o nome qualificado, descrição em português (O que foi feito /
  Por quê / Como testar). A skill `abrir-pr` não se aplica, porque é do fluxo Cargozilla.
- **Revisão:** como no Rancho, quem constrói revisa e faz merge dos próprios PRs e fecha o release 1.0.0 sem parar para
  aprovação. O usuário revisa no GitHub quando quiser. *(Decisão do Rancho trazida para cá; o usuário pode trocar.)*

## Abordagens consideradas

O app em si tem um caminho só, que as normas do Rancho já definem. A escolha foi sobre como cada versão vira APK:

| | Abordagem | Troca | Decisão |
|-|-|-|-|
| A | GitHub Actions na tag `v*`: testa, gera o APK assinado com a chave dos secrets e cria o release | Automático, igual ao deploy do Rancho, grátis em repositório público. Pede cadastrar a chave como secret uma vez. | **Escolhida** (o usuário delegou a decisão) |
| B | Comando local no fim do release (`flutter build apk` + `gh release create`) | Nada a configurar, mas depende do PC e de lembrar de rodar | Descartada |
| C | fastlane ou Firebase App Distribution | Uma ferramenta a mais só para publicar um APK | Descartada |

O repositório é público porque o release de um repositório privado só pode ser baixado por quem tem acesso a ele.
Foi a escolha do usuário (opção 1, entre público, código privado com repositório de releases separado, ou APK pelo
WhatsApp).

## Regras do jogo (funções puras, `lib/jogo/regras.dart`)

Reconstruídas do bytecode do app analisado e conferidas no relatório. O estado é imutável e a rodada tem:

| Campo | Significado |
|-|-|
| `modo` | `sortear` ou `escolher` |
| `menor`, `maior` | a faixa aberta, inclusive nas duas pontas |
| `secreto` | o número secreto, ou nulo enquanto ninguém escondeu |
| `palpites` | quantos palpites já foram feitos |
| `situacao` | `escondendo`, `jogando`, `achou` ou `encurralou` |

- **`ultimoNumero = 50`.**
- **`novaRodada(modo, sortear)`:**
  - Começa com `menor` 1, `maior` 50 e `palpites` 0.
  - Em `sortear`: `secreto` = sorteio uniforme de 1 a 50 e `situacao` `jogando`.
  - Em `escolher`: `secreto` nulo e `situacao` `escondendo`.
  - `sortear` é a fonte aleatória injetada: `Random()` no app e semente fixa nos testes.
- **`aberto(rodada, n)`:** `menor ≤ n ≤ maior`.
- **`restantes(rodada)`:** `maior − menor + 1`.
- **`acabou(rodada)`:** `situacao` é `achou` ou `encurralou`.
- **`esconder(rodada, n)`:** só funciona em `escondendo` com `n` aberto. Grava `secreto = n` e passa para `jogando`.
  Fora disso, devolve a rodada sem mudança.
- **`palpitar(rodada, n)`:**
  - Só funciona em `jogando`, com `secreto` definido e `n` aberto. Fora disso, devolve a rodada sem mudança.
  - Soma 1 em `palpites`.
  - Se `n == secreto`, a situação vira `achou`.
  - Se `n < secreto`, `menor` vira `n + 1`. Se `n > secreto`, `maior` vira `n − 1`.
  - No modo `escolher`, se depois disso `restantes == 1`, a situação vira `encurralou`: quem escondeu perde.
  - No modo `sortear`, quando sobra só o secreto a rodada continua: o próximo jogador é obrigado a tocá-lo.

**Intervalo** (`lib/jogo/intervalo.dart`):
- `rodadasPorJogador = 3`. `rodadasAteIntervalo(jogadores) = jogadores × 3`.
- Uma rodada conta quando termina (`acabou`). Uma rodada abandonada por "Novo jogo" ou pela troca de modo no meio não
  conta.
- Quando o contador chega a `rodadasAteIntervalo`, o próximo "Jogar de novo" ou "Trocar modo" abre o intervalo em vez
  de uma rodada nova, e o contador volta a 0.
- O intervalo guarda a **hora de término** (`DateTime` em ms), e não um contador regressivo. O tempo restante é
  `término − agora`, recalculado a cada segundo e ao voltar ao app.

## Telas e fluxo

```
Abrir app ─► intervalo pendente (término > agora)? ─► sim: tela Intervalo
                         │ não
                         ▼
               Quantos jogadores? ─► Começar ─► Jogo (modo Sortear)
                                                  │ rodada termina
                                                  ▼
                                        Sheet "Perdeu!" ─► Jogar de novo / Trocar modo
                                                  │ contador == jogadores×3?
                                         não ◄────┴────► sim: tela Intervalo ─► fim ou pular ─► Jogo
```

- **Jogadores:** número grande com botões − e +, entre 2 e 20, um texto curto ("3 rodadas por jogador, pausa a cada
  N rodadas") e o botão **Começar**.
- **Jogo:**
  - **Topo:** o título com a faixa ("18 a 37") ou "Só sobrou o 23", e uma dica de uma linha.
  - **Centro:** grade de 10 linhas × 5 colunas com os números de 1 a 50. Células fora da faixa ficam apagadas e
    desabilitadas. No modo escolher, enquanto alguém esconde o número, as células usam a cor de destaque.
  - **Rodapé:** os botões **Sortear** e **Escolher**, e o botão **?** com as regras.
  - **No topo da tela:** acesso a **Jogadores** (volta para a pergunta e zera o contador) e a **Configurações**.
  - **Indicador discreto:** "rodada 7 de 15 até o intervalo".
- **Trocar de modo no meio da rodada:** se a rodada está em `jogando` com pelo menos 1 palpite, aparece a confirmação
  "Começar outro jogo? A rodada atual será perdida." Fora disso, troca direto.
- **Fim da rodada:** um sheet mostra o número secreto, quem perde ("quem tocou no 23" ou "quem escondeu") e quantos
  palpites foram feitos. No modo escolher, também diz que quem perdeu esconde o próximo. Os botões são **Jogar de
  novo** e **Trocar para {outro modo}**.
- **Intervalo:**
  - Mostra a contagem `mm:ss` grande, quantas rodadas foram jogadas e o botão **Pular intervalo**.
  - Quando o tempo acaba, toca o som com vibração e o botão vira **Voltar ao jogo**.
  - Voltar ao jogo começa uma rodada nova no último modo usado.
  - O botão voltar do Android não sai do intervalo: é preciso pular.
  - **A tela fica acesa enquanto a tela de intervalo está aberta** *(escolha do usuário)*. Isso usa
    `FLAG_KEEP_SCREEN_ON`, ligado e desligado por um `MethodChannel` de poucas linhas no `MainActivity`, sem
    dependência nova. Se alguém apagar a tela pelo botão, o aviso só toca quando ela voltar, e a contagem continua
    certa porque é calculada pela hora de término.
  - O aviso do fim é o som de fim de intervalo, tocado uma vez no volume de mídia, mais `heavyImpact`. Não usa o canal
    de alarme nem repete. *(Decisão de quem constrói.)*
- **Configurações:** a duração do intervalo em minutos, com − e +, de 1 a 30. O valor é salvo ao mudar.
- **Regras (?):** um texto curto, escrito por nós, explicando o objetivo e os dois modos.

## Som e vibração

- **Derrota:** o som escolhido pelo usuário, `~/Downloads/tmp61fq4oi1.mp3` (1,8 s, do "Botão de Memes"), copiado
  para `assets/sons/derrota.mp3` *(escolha do usuário)*. Ele toca quando alguém toca no número secreto e também quando
  quem escondeu fica encurralado, porque os dois casos são o fim da rodada *(decisão de quem constrói)*. Na
  comparação da forma de onda, ele não tem relação com os sons do app analisado (correlação próxima de 0).
- **Três sons nossos:** início da rodada, palpite e fim do intervalo. São gerados por um script no próprio repositório
  (tons sintetizados em WAV, curtos e pequenos) e commitados em `assets/sons/`.
- **Vibração** com `HapticFeedback`:

| Momento | Vibração |
|-|-|
| Início da rodada | `mediumImpact` |
| Palpite | `lightImpact` |
| Derrota e fim do intervalo | `heavyImpact` |

## Arquitetura

```
lib/
  main.dart                 app, tema, decide a tela inicial (intervalo pendente ou jogadores)
  jogo/regras.dart          rodada imutável e funções puras (acima)
  jogo/intervalo.dart       contas do intervalo (puras, recebem "agora")
  preferencias.dart         shared_preferences: jogadores, minutos do intervalo, término pendente
  feedback.dart             sons (audioplayers) + vibração
  telas/jogadores.dart, telas/jogo.dart, telas/intervalo.dart, telas/configuracoes.dart
test/
  regras_test.dart, intervalo_test.dart, fluxo_test.dart (widget: jogadores → jogo → derrota → intervalo)
tool/gerar_sons.py          gera assets/sons/{inicio,palpite,fim_intervalo}.wav (só stdlib); derrota.mp3 vem do usuário
```

- **Estado:** a sessão (jogadores, contador e modo atual) fica em memória, na tela de jogo. No aparelho ficam a
  duração do intervalo, o último número de jogadores e o término do intervalo pendente. Se o app for morto no meio, o
  contador recomeça, e isso é aceito.
- **Navegação:** `Navigator` simples. O jogo fica sempre em retrato.

## Publicação (GitHub Actions + Releases)

- **Chave de assinatura:**
  - Gerada uma vez com `keytool`, guardada fora do repositório (`~/.android/emprensadinho-release.jks`). O usuário
    precisa de um backup dela: sem a chave, ninguém consegue atualizar o app instalado.
  - `android/key.properties` fica no `.gitignore`. O `build.gradle` lê esse arquivo quando ele existe; sem ele, o build
    de release local cai na assinatura de debug, com um aviso.
- **Secrets do repositório**, cadastrados com `gh secret set -R gsubp/emprensadinho`: `ANDROID_KEYSTORE_BASE64`,
  `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS` e `ANDROID_KEY_PASSWORD`.
- **`.github/workflows/release.yml`**, disparado em `push` de tag `v*`:
  - Checkout, Java 17 e Flutter 3.41.4 com a versão fixa.
  - `flutter test` e `flutter analyze`.
  - Monta a chave a partir dos secrets.
  - Gera o APK com `flutter build apk --release --build-name=<X.Y.Z da tag> --build-number=<X×10000+Y×100+Z>`. O
    `versionCode` sempre cresce e sai da própria tag.
  - Cria o release com `gh release create <tag> emprensadinho-<tag>.apk --generate-notes`, com `contents: write`.
- **APK universal:** um arquivo só, que funciona em qualquer celular.
- **README:** o link "baixar a última versão"
  (`https://github.com/gsubp/emprensadinho/releases/latest`) e como instalar: permitir "instalar apps desconhecidos"
  e, para atualizar, instalar o APK novo por cima do anterior.

## Git flow (features)

1. `setup`: projeto Flutter, `applicationId`, ícone e nome, `CLAUDE.md`, README e este documento.
   - O `.gitignore` deixa de fora: a análise (`ANALISE-ZERO-A-CINQUENTA.md`), `.remember/`, `.playwright-mcp/` (tem os
     XAPKs baixados do APKPure, que não podem ir para um repositório público) e `.github/modernize/` (hooks de uma
     extensão do editor, com telemetria, que não são do projeto).
   - Antes do primeiro commit, quem constrói confere com `git status` que só entrou o que é do projeto.
2. `jogo`: regras com testes, tela de jogo, sons e vibração.
3. `jogadores-intervalo`: pergunta de jogadores, contador, tela de intervalo, configurações e widget test do fluxo.
4. `release-apk`: assinatura, workflow e README de instalação.

Depois disso, o `release/1.0.0` e a tag `v1.0.0`. O workflow publica o APK, e quem constrói confere se o arquivo
aparece no release.

## Visual

Não há canvas aprovado. Telas limpas, escuras ou claras a critério de quem constrói, com **paleta e fonte próprias,
diferentes das do app analisado** (lá: roxo `#0F0D1A`/`#7C5CFF`, amarelo `#FFD23F` e Nunito). Números grandes, fáceis de
tocar no meio da roda. O ícone é desenhado por nós: um ícone adaptativo simples com o número 50 ou duas setas fechando.
*(Decisão de quem constrói.)*

## Deixado para quem constrói

- **Visual:** paleta, fonte (uma só, empacotada ou a padrão do sistema), ícone, textos exatos das dicas e das regras, e
  o timbre dos sons.
- **Detalhes de tela:** animação das células ao fechar a faixa e a disposição do indicador "rodada X de N".
- **Conferência manual:** no emulador `Pixel_3a_API_34`, já existente. Testar o fluxo completo e um intervalo de 1
  minuto, conferindo que a tela não apaga e que o aviso toca. Depois, apagar a tela no meio de um intervalo e voltar,
  conferindo que o tempo restante está certo.

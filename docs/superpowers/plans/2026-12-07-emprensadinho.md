# Plano de implementação do Emprensadinho

> **Para agentes:** SUB-SKILL OBRIGATÓRIA: use superpowers:subagent-driven-development (recomendado) ou
> superpowers:executing-plans para implementar este plano tarefa por tarefa. Os passos usam checkbox (`- [ ]`).

**Objetivo:** fazer o app Android em Flutter do jogo de roda do número secreto (1 a 50, modos Sortear e Escolher), com
intervalo a cada 3 rodadas por jogador. Cada tag `v*` publica um APK assinado no GitHub Releases.

**Arquitetura:**
- Regras e contas do intervalo ficam em funções puras (`lib/jogo/`), com testes unitários.
- As telas são `StatefulWidget` e recebem um `Ambiente` com preferências, efeitos, aleatoriedade e relógio, que os
  testes trocam por versões falsas.
- Um `MethodChannel` mantém a tela acesa no intervalo.
- O GitHub Actions gera e publica o APK quando uma tag é enviada.

**Stack:** Flutter 3.41.4 / Dart 3.11.1 (`~/flutter`), `shared_preferences`, `audioplayers`, Kotlin (`MainActivity`),
GitHub Actions.

**Spec:** `docs/superpowers/specs/2026-12-07-emprensadinho-design.md`. Leia junto com este plano.

## Restrições globais

- **Ambiente:** Flutter **3.41.4** em `~/flutter/bin` (rodar `export PATH="$HOME/flutter/bin:$PATH"` antes). Só
  Android. `applicationId` `dev.gsubp.emprensadinho`, nome exibido **Emprensadinho**, `minSdk = 26` (o ícone
  adaptativo dispensa PNGs antigos) *(decisão do plano)*. Só retrato (`android:screenOrientation="portrait"`).
- **Dependências:** só `shared_preferences` e `audioplayers`. A vibração usa `HapticFeedback` e os ícones são os
  Material do próprio Flutter.
- **Código:** sem Provider, Riverpod, Bloc, GetIt ou bibliotecas de rota ou de UI. Estado em `StatefulWidget`.
- **Português:**
  - Identificadores do domínio, textos da tela e commits.
  - Commits no formato `tipo: descrição`, terminando com a linha
    `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- **Conteúdo próprio:** nada de frase, som, paleta, fonte ou ícone do Zero a Cinquenta. Os textos ficam abaixo, e só
  o `derrota.mp3` vem de fora, escolhido pelo usuário.
- **Repositório público:** chave, senha, `key.properties`, `ANALISE-ZERO-A-CINQUENTA.md`, `.remember/`,
  `.playwright-mcp/` e `.github/modernize/` **nunca** entram no git.
- **Medidas:** alvos de toque com pelo menos 48 dp, e tudo cabendo em 360 × 640 dp.
- **Fechar feature** (repetido no fim de cada feature, com `<nome>` e o título):
  ```bash
  git push -u origin feature/<nome>
  gh pr create -R gsubp/emprensadinho --base develop --head feature/<nome> --title "<tipo>: <descrição>" \
    --body "$(printf '## O que foi feito\n...\n\n## Por quê\n...\n\n## Como testar\n...\n\n🤖 Generated with [Claude Code](https://claude.com/claude-code)')"
  gh pr merge -R gsubp/emprensadinho --merge --delete-branch
  git checkout develop && git pull --ff-only
  ```
  Use sempre `-R gsubp/emprensadinho`, porque a conta também é membro de uma org da empresa. Quem constrói faz o merge
  dos próprios PRs.

### Textos fixados (os testes procuram exatamente por eles)

| Onde | Texto |
|-|-|
| Título da faixa | `{menor} a {maior}` (ex.: `11 a 50`) |
| Dica, sortear sem palpite | `Já sorteei um número. Passe o celular e boa sorte!` |
| Dica, escolher sem palpite | `Pronto, está escondido. Passe o celular.` |
| Dica, com palpites | `{restantes} números ainda em jogo.` |
| Sortear, sobrou 1 | título `Só resta o {n}`, dica `Agora não tem saída: toque nele.` |
| Escondendo | título `Hora de esconder`, dica `Escolha um número escondido dos outros.` |
| Botões de modo | `Sortear`, `Escolher`; tooltip do botão de regras `Como funciona` |
| Regras | título `Como funciona`, botão `Fechar` |
| Resultado, achou | título `Achou o número!`; `O {n} era o número! Quem tocou nele paga a prenda.`; `{p} palpite nesta rodada.` / `{p} palpites nesta rodada.`; no modo escolher, mais `Quem perdeu esconde o número da próxima rodada.` |
| Resultado, encurralou | título `Emprensado!`; `Ninguém tocou no {n} e a faixa fechou nele. Quem escondeu paga a prenda.` |
| Botões do resultado | `Nova rodada`, `Mudar para Escolher` / `Mudar para Sortear` |
| Confirmação | `Abandonar a rodada?`, `Os palpites desta rodada serão perdidos.`, `Abandonar`, `Continuar` |
| Jogadores | `Quantos jogadores?`, `Intervalo a cada {N} rodadas (3 por jogador).`, `Começar`; tooltips `Menos` e `Mais` |
| Indicador no jogo | `Rodada {k} de {N} até o intervalo`; tooltips `Jogadores` e `Configurações` |
| Intervalo | `Intervalo`, `mm:ss`, `{n} rodadas jogadas. Hora de respirar!` (sem número: `Hora de respirar!`), `Pular intervalo`; no fim, `Fim do intervalo!` e `Voltar ao jogo` |
| Configurações | `Configurações`, `Duração do intervalo`, `{m} min`; tooltips `Menos` e `Mais` |

## Pontos de atenção na revisão

1. **Tela pequena (360 × 640 dp):** a grade 10 × 5, o cabeçalho e o rodapé cabem sem overflow (Tarefa 4).
2. **Toque duplo rápido na mesma célula:** conta um palpite só (Tarefa 4).
3. **Intervalo que termina com o app em segundo plano:** ao voltar, mostra `00:00` e `Voltar ao jogo` e toca o aviso
   uma vez, nunca tempo negativo (Tarefa 6).
4. **App morto durante o intervalo:** ao abrir, volta ao intervalo com o tempo certo; se já passou, vai para
   `Quantos jogadores?` (Tarefa 6).
5. **Botão voltar do Android no intervalo:** não sai do intervalo (Tarefa 6).

---

### Tarefa 1: setup (repositório, projeto Flutter, ícone, docs)

**Arquivos:**
- Criar: `.gitignore` (raiz), `CLAUDE.md`, `README.md` e o projeto via `flutter create`
- Criar: `android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml`,
  `android/app/src/main/res/drawable/ic_launcher_foreground.xml`, `android/app/src/main/res/values/ic_launcher.xml`
  (cor `ic_launcher_background`)
- Modificar: `android/app/build.gradle.kts` (`minSdk = 26`), `android/app/src/main/AndroidManifest.xml` (`android:label`,
  `android:screenOrientation`)
- Apagar: `android/app/src/main/res/mipmap-*/ic_launcher.png` e o `test/widget_test.dart` do template

**Interfaces:** produz o repositório `gsubp/emprensadinho` (público) com `main` e `develop`, e `lib/main.dart` mínimo.

- [ ] **Passo 1: criar o repositório git e o git flow.**
  - `git init -b main`.
  - `.gitignore` da raiz com: `ANALISE-ZERO-A-CINQUENTA.md`, `.remember/`, `.playwright-mcp/`, `.github/modernize/`,
    `*.jks`, `*.keystore` e `key.properties`.
  - Commit `docs: design e plano do Emprensadinho` com `.gitignore`, `docs/`.
  - Configurar o git flow: `git flow init -d`, depois `git config gitflow.branch.master main` e
    `git config gitflow.prefix.versiontag v`.
  - Conferir: `git config gitflow.branch.develop` → `develop`.
- [ ] **Passo 2: criar o repositório no GitHub e enviar.**
  - `gh repo create gsubp/emprensadinho --public -d "Jogo de roda do número secreto (uso pessoal)"`
  - `git remote add origin git@github.com:gsubp/emprensadinho.git && git remote -v`. Esperado: só `gsubp/emprensadinho`.
  - `git push -u origin main develop`
- [ ] **Passo 3:** `git flow feature start setup` e depois
  `flutter create --org dev.gsubp --project-name emprensadinho --platforms android --empty .`
- [ ] **Passo 4: ajustar `minSdk`, nome, orientação e ícone.**
  - Fundo do ícone na cor de destaque da paleta (Tarefa 4: `#FF9F1C`).
  - O foreground é um vetor nosso: duas barras verticais fechando sobre um ponto no centro (a faixa "emprensando" o
    número).
  - Apagar os PNGs `mipmap-*/ic_launcher.png` e o `test/widget_test.dart`.
- [ ] **Passo 5: escrever o `CLAUDE.md` e o `README.md`, em português.**
  - **`CLAUDE.md`, no estilo do Rancho:**
    - o que é o app e o link para a spec;
    - os comandos (`flutter test`, `flutter analyze`, `flutter build apk`);
    - as convenções de arquitetura (`lib/jogo/` puro, `Ambiente`, textos fixados nos testes);
    - o versionamento (git flow, `-R gsubp/emprensadinho`, PR em português, repositório público e o que nunca entra
      no git).
  - **`README.md`:** o que é e como rodar. A instalação entra na Tarefa 7.
- [ ] **Passo 6: verificar.**
  - `flutter analyze`. Esperado: `No issues found!`
  - `flutter build apk --debug`, depois
    `~/Android/Sdk/build-tools/36.1.0/aapt2 dump badging build/app/outputs/flutter-apk/app-debug.apk | grep -E "^package|application-label:|minSdkVersion"`.
    Esperado: `dev.gsubp.emprensadinho`, `Emprensadinho` e `26`.
- [ ] **Passo 7: commitar.**
  - `git status`. Esperado: nenhum arquivo de `.remember/`, `.playwright-mcp/`, `.github/modernize/` nem
    `ANALISE-ZERO-A-CINQUENTA.md`.
  - Commit `chore: projeto Flutter do Emprensadinho`.
  - Fechar a feature `setup` com o título `chore: projeto Flutter do Emprensadinho`.

### Tarefa 2: regras do jogo (feature `jogo`)

**Arquivos:**
- Criar: `lib/jogo/regras.dart`, `test/apoio.dart`, `test/regras_test.dart`

**Interfaces:**
- Produz:
  ```dart
  enum Modo { sortear, escolher }
  enum Situacao { escondendo, jogando, achou, encurralou }
  const ultimoNumero = 50;
  class Rodada { // imutável; const ctor com todos os campos nomeados e required
    final Modo modo; final int menor; final int maior; final int? secreto; final int palpites; final Situacao situacao;
  }
  Rodada novaRodada(Modo modo, Random aleatorio); // sortear: secreto = aleatorio.nextInt(ultimoNumero) + 1
  bool aberto(Rodada r, int n);
  int restantes(Rodada r);
  bool acabou(Rodada r);
  Rodada esconder(Rodada r, int n);   // inválido → devolve o mesmo objeto (identical)
  Rodada palpitar(Rodada r, int n);   // inválido → devolve o mesmo objeto (identical)
  ```
- Produz, em `test/apoio.dart`: `class Fixo implements Random`, em que `nextInt(max)` confere `max == ultimoNumero` e
  devolve o valor dado; os outros métodos lançam `UnimplementedError`.

- [ ] **Passo 1:** `git flow feature start jogo`
- [ ] **Passo 2: escrever os testes que falham** em `test/regras_test.dart`, um `test` por linha:
  - **Nova rodada:**
    - `novaRodada(Modo.sortear, Fixo(24))` → secreto 25, menor 1, maior 50, palpites 0, `Situacao.jogando`.
    - `Fixo(0)` → secreto 1. `Fixo(49)` → secreto 50.
    - `novaRodada(Modo.escolher, Fixo(0))` → secreto `null`, `Situacao.escondendo`.
  - **Esconder:**
    - Escondendo, `esconder(r, 30)` → secreto 30, `jogando`.
    - `esconder(r, 0)` e `esconder(r, 51)` → `identical(resultado, r)`.
    - `esconder` numa rodada `jogando` → `identical`.
  - **Palpitar:**
    - Secreto 25: `palpitar(r, 10)` → menor 11, maior 50, palpites 1, `jogando`. `palpitar(r, 40)` → maior 39.
    - `palpitar(r, 25)` → `achou`, palpites 1.
    - Depois de menor 11, `palpitar(r, 5)` → `identical`. Rodada `achou` + `palpitar` → `identical`.
    - Rodada `escondendo` + `palpitar` → `identical`.
  - **Sobrou um:**
    - Sortear com secreto 25: `palpitar(palpitar(r, 24), 26)` → `jogando`, `restantes == 1`. Com mais
      `palpitar(..., 25)` → `achou`.
    - Escolher com secreto 30: `palpitar(palpitar(r, 29), 31)` → `encurralou`. Com só `palpitar(r, 29)` → `jogando`.
  - **Acabou:** `acabou` é `true` só para `achou` e `encurralou`.
- [ ] **Passo 3:** `flutter test test/regras_test.dart`. Esperado: FALHA (`regras.dart` não existe).
- [ ] **Passo 4:** implementar `lib/jogo/regras.dart` conforme as interfaces e a seção "Regras do jogo" da spec.
- [ ] **Passo 5:** `flutter test test/regras_test.dart`. Esperado: todos passam.
- [ ] **Passo 6:** commit `feat: regras do jogo`

### Tarefa 3: sons e efeitos (feature `jogo`)

**Arquivos:**
- Criar: `tool/gerar_sons.py`, `assets/sons/{inicio,palpite,fim_intervalo}.wav`, `assets/sons/derrota.mp3`,
  `lib/efeitos.dart`, `test/efeitos_test.dart`
- Modificar: `pubspec.yaml` (dependência `audioplayers` e `assets: [assets/sons/]`)

**Interfaces:**
- Produz:
  ```dart
  class Efeitos {
    Efeitos();              // toca o som e vibra
    Efeitos.silencioso();   // não faz nada (testes)
    Future<void> inicio();       // inicio.wav        + HapticFeedback.mediumImpact
    Future<void> palpite();      // palpite.wav       + HapticFeedback.lightImpact
    Future<void> derrota();      // derrota.mp3       + HapticFeedback.heavyImpact
    Future<void> fimIntervalo(); // fim_intervalo.wav + HapticFeedback.heavyImpact
  }
  ```
- Uma falha de áudio é capturada e ignorada: o jogo continua. Use um `AudioPlayer` por som, com
  `PlayerMode.lowLatency`.

- [ ] **Passo 1: escrever `tool/gerar_sons.py`**, só com stdlib (`wave`, `math`, `struct`), mono, 44,1 kHz, 16 bits,
  com rampa de entrada e de saída:
  - `inicio`: dois tons subindo, 523 Hz e depois 784 Hz, 120 ms cada.
  - `palpite`: um clique de 660 Hz, 50 ms.
  - `fim_intervalo`: três notas, 784, 988 e 1175 Hz, 180 ms cada.
  - Rodar `python3 -I tool/gerar_sons.py`.
- [ ] **Passo 2:** `cp ~/Downloads/tmp61fq4oi1.mp3 assets/sons/derrota.mp3`. Rodar `flutter pub add audioplayers` e
  declarar os assets.
- [ ] **Passo 3: escrever os testes que falham** em `test/efeitos_test.dart`:
  - `os quatro sons existem`: cada um dos 4 arquivos de `assets/sons/` existe e tem mais de 1 KB.
  - `silencioso não chama plataforma`: os 4 métodos de `Efeitos.silencioso()` completam dentro de `testWidgets`.
- [ ] **Passo 4:** `flutter test test/efeitos_test.dart`. Esperado: FALHA (`Efeitos` não existe).
- [ ] **Passo 5:** implementar `lib/efeitos.dart`.
- [ ] **Passo 6:** `flutter test test/efeitos_test.dart`. Esperado: passa.
- [ ] **Passo 7:** commit `feat: sons e vibração`

### Tarefa 4: tema e tela de jogo (feature `jogo`)

**Arquivos:**
- Criar: `lib/tema.dart`, `lib/ambiente.dart`, `lib/telas/jogo.dart`, `test/jogo_test.dart`
- Modificar: `lib/main.dart`

**Interfaces:**
- Consome: a Tarefa 2 inteira e `Efeitos` (Tarefa 3).
- Produz:
  ```dart
  class Ambiente { const Ambiente({required this.efeitos, required this.aleatorio}); final Efeitos efeitos; final Random aleatorio; }
  ThemeData temaEmprensadinho();
  class TelaJogo extends StatefulWidget { const TelaJogo({super.key, required this.ambiente}); }
  class EmprensadinhoApp extends StatelessWidget { const EmprensadinhoApp({super.key, required this.ambiente}); } // home: TelaJogo
  ```
- **Paleta**, que é decisão do plano e difere do app analisado:

  | Nome | Cor |
  |-|-|
  | fundo | `#101418` |
  | superfície | `#1B2128` |
  | borda | `#2A323C` |
  | texto | `#F2F5F7` |
  | texto apagado | `#9AA5B1` |
  | célula aberta | `#2EC4B6`, texto `#06201D` |
  | célula fechada | `#161B21`, texto `#3A4450` |
  | destaque | `#FF9F1C`, texto `#1A1000` |
  | perdeu | `#E71D36`, texto `#FFFFFF` |

  Fonte padrão do sistema.
- **Layout:**
  - **Cabeçalho:** título com 34 sp e dica.
  - **Grade:** 10 linhas × 5 colunas em `Expanded`; a célula fechada encolhe para 0,86 em 200 ms.
  - **Rodapé:** `Sortear`, `Escolher` e o botão de regras.
- **Comportamento:**
  - Começa em `novaRodada(Modo.sortear, ...)` com `efeitos.inicio()`.
  - **Toque numa célula:** quando `escondendo`, chama `esconder` e `inicio()`. Senão, chama `palpitar`. Se a rodada
    acabou, roda `derrota()` e abre o sheet de resultado; se não, roda `palpite()`.
  - **Sheet de resultado:** não fecha ao tocar fora. Ele devolve o `Modo` da próxima rodada; o voltar do Android
    devolve `null`, que vale o modo atual. No topo, o número secreto aparece grande (52 sp) num círculo de 112 dp na
    cor "perdeu". É a revelação da spec.
  - **Troca de modo:** com a rodada `jogando` e `palpites > 0`, abre o sheet de confirmação; senão, troca direto.
  - A tela não guarda segundo estado de palpite, porque o toque duplo é resolvido pelas regras puras.

- [ ] **Passo 1: escrever os testes que falham** em `test/jogo_test.dart`.
  - Use `ambiente = Ambiente(efeitos: Efeitos.silencioso(), aleatorio: Fixo(24))`, ou seja, secreto 25.
  - Use `await tester.pumpWidget(EmprensadinhoApp(ambiente: ambiente))`.
  - Testes:
    - `abre sorteando`: `1 a 50` e `Já sorteei um número. Passe o celular e boa sorte!`
    - `palpite errado fecha a faixa`: tocar `10` → `11 a 50` e `40 números ainda em jogo.`
    - `toque duplo conta um palpite`: tocar `10` duas vezes e depois `25` → `2 palpites nesta rodada.`
    - `achou`: tocar `25` → `Achou o número!` e `O 25 era o número! Quem tocou nele paga a prenda.` e
      `1 palpite nesta rodada.`. Tocar `Nova rodada` → `1 a 50`.
    - `sobrou um no sortear`: tocar `24` e `26` → `Só resta o 25` e `Agora não tem saída: toque nele.`
    - `escolher e encurralar`:
      - Tocar `Escolher` → `Hora de esconder`.
      - Tocar `30` → `Pronto, está escondido. Passe o celular.`
      - Tocar `29` e `31` → `Emprensado!` e `Ninguém tocou no 30 e a faixa fechou nele. Quem escondeu paga a prenda.`
      - Tocar `Mudar para Sortear` → `1 a 50`.
    - `confirma antes de abandonar`:
      - Tocar `10` e depois `Escolher` → `Abandonar a rodada?`.
      - `Continuar` → `11 a 50`.
      - De novo `Escolher` e `Abandonar` → `Hora de esconder`.
    - `cabe em 360x640`: `tester.view.physicalSize = const Size(360, 640) * 3` e `devicePixelRatio = 3`. Montar e
      tocar `10` → `tester.takeException()` é `null`. Restaurar com `addTearDown(tester.view.reset)`.
    - `regras`: tocar o tooltip `Como funciona` → `Como funciona`; tocar `Fechar` → o sheet some.
- [ ] **Passo 2:** `flutter test test/jogo_test.dart`. Esperado: FALHA (as telas não existem).
- [ ] **Passo 3:** implementar `lib/tema.dart`, `lib/ambiente.dart` e `lib/telas/jogo.dart`.
  - `lib/main.dart` roda
    `EmprensadinhoApp(ambiente: Ambiente(efeitos: Efeitos(), aleatorio: Random()))`.
  - Escreva o texto das regras do `Como funciona` com palavras nossas: o objetivo, `Sortear` e `Escolher`.
- [ ] **Passo 4:** `flutter test && flutter analyze`. Esperado: todos passam e `No issues found!`
- [ ] **Passo 5: commitar e fechar a feature.**
  - Commit `feat: tela de jogo`.
  - Fechar a feature `jogo` com o título `feat: jogo com os modos Sortear e Escolher`.

### Tarefa 5: contas do intervalo e preferências (feature `jogadores-intervalo`)

**Arquivos:**
- Criar: `lib/jogo/intervalo.dart`, `lib/preferencias.dart`, `test/intervalo_test.dart`, `test/preferencias_test.dart`
- Modificar: `pubspec.yaml` (`flutter pub add shared_preferences`)

**Interfaces:**
- Produz:
  ```dart
  const rodadasPorJogador = 3;
  const minJogadores = 2, maxJogadores = 20, jogadoresPadrao = 4;
  const minMinutos = 1, maxMinutos = 30, minutosPadrao = 5;
  int rodadasAteIntervalo(int jogadores);                                  // jogadores * 3
  bool horaDoIntervalo({required int rodadasJogadas, required int jogadores});
  Duration tempoRestante(DateTime fim, DateTime agora);                    // nunca negativo
  String formatarTempo(Duration d);                                        // "mm:ss", arredonda o segundo para cima

  class Preferencias {
    Preferencias(SharedPreferences p);
    static Future<Preferencias> carregar();
    int get jogadores;                 Future<void> salvarJogadores(int n);          // chave 'jogadores', clamp 2..20
    int get minutosIntervalo;          Future<void> salvarMinutosIntervalo(int m);   // chave 'minutos_intervalo', clamp 1..30
    DateTime? get fimIntervalo;        Future<void> salvarFimIntervalo(DateTime? fim); // chave 'fim_intervalo_ms'; null apaga
  }
  ```

- [ ] **Passo 1:** `git flow feature start jogadores-intervalo` e depois `flutter pub add shared_preferences`
- [ ] **Passo 2: escrever os testes que falham.**
  - **`test/intervalo_test.dart`:**
    - `rodadasAteIntervalo(5) == 15`, `(4) == 12`, `(2) == 6`.
    - `horaDoIntervalo(rodadasJogadas: 14, jogadores: 5)` → false; com 15 → true.
    - `tempoRestante(fim, fim.add(1s)) == Duration.zero`; `tempoRestante(fim, fim.subtract(90s)) == 90s`.
    - `formatarTempo`:

      | Entrada | Saída |
      |-|-|
      | 5 min | `05:00` |
      | 59 001 ms | `01:00` |
      | 1 ms | `00:01` |
      | zero | `00:00` |
      | 30 min | `30:00` |
  - **`test/preferencias_test.dart`**, com `SharedPreferences.setMockInitialValues`:
    - `padrões`: com `{}`, `jogadores == 4`, `minutosIntervalo == 5` e `fimIntervalo == null`.
    - `ida e volta`: os 3 valores salvos voltam iguais.
    - `valores corrompidos`: `{'jogadores': 0, 'minutos_intervalo': 99}` → 2 e 30.
    - `apagar fim`: `salvarFimIntervalo(null)` deixa `fimIntervalo == null`.
- [ ] **Passo 3:** `flutter test test/intervalo_test.dart test/preferencias_test.dart`. Esperado: FALHA.
- [ ] **Passo 4:** implementar `lib/jogo/intervalo.dart` e `lib/preferencias.dart`.
- [ ] **Passo 5:** rodar de novo. Esperado: passa.
- [ ] **Passo 6:** commit `feat: contas do intervalo e preferências`

### Tarefa 6: telas de jogadores, intervalo e configurações, e tela acesa (feature `jogadores-intervalo`)

**Arquivos:**
- Criar: `lib/tela_acesa.dart`, `lib/telas/jogadores.dart`, `lib/telas/intervalo.dart`, `lib/telas/configuracoes.dart`,
  `test/fluxo_test.dart`
- Modificar: `lib/ambiente.dart`, `lib/telas/jogo.dart`, `lib/main.dart`, `test/jogo_test.dart` (o novo
  `Ambiente`), `android/app/src/main/kotlin/dev/gsubp/emprensadinho/MainActivity.kt`

**Interfaces:**
- Consome: a Tarefa 5 inteira, `TelaJogo` e `Ambiente` (Tarefa 4).
- Produz:
  ```dart
  // Ambiente passa a ter: required Preferencias preferencias, DateTime Function() agora (padrão DateTime.now)
  const canalTela = MethodChannel('dev.gsubp.emprensadinho/tela');
  Future<void> manterTelaAcesa(bool ligar); // invokeMethod('manterAcesa', ligar)
  class TelaJogadores extends StatefulWidget { const TelaJogadores({super.key, required this.ambiente}); }
  class TelaJogo ... { const TelaJogo({super.key, required this.ambiente, required this.jogadores}); }
  class TelaIntervalo extends StatefulWidget {
    const TelaIntervalo({super.key, required this.ambiente, required this.fim, required this.aoSair, this.rodadasJogadas});
    final DateTime fim; final VoidCallback aoSair; final int? rodadasJogadas;
  }
  class TelaConfiguracoes extends StatefulWidget { const TelaConfiguracoes({super.key, required this.ambiente}); }
  ```
- **Kotlin:** o `MainActivity` registra o canal no `configureFlutterEngine`. O `manterAcesa` com `true` ou `false`
  chama `window.addFlags` ou `window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)` e responde
  `result.success(null)`.
- **Abertura do app (`EmprensadinhoApp`):**
  - Se `preferencias.fimIntervalo` está no futuro, abre a `TelaIntervalo` com `aoSair` trocando para `TelaJogadores`.
  - Se está no passado, apaga a preferência e abre a `TelaJogadores`.
- **`TelaJogadores`:** botões − e + entre 2 e 20, valor inicial de `preferencias.jogadores`. `Começar` salva o valor e
  substitui a tela pela `TelaJogo`.
- **`TelaJogo`:**
  - Soma 1 em `rodadasJogadas` quando a rodada acaba.
  - Ao escolher a próxima rodada com `horaDoIntervalo` verdadeiro:
    - Grava `fim = agora() + minutosIntervalo` com `salvarFimIntervalo`.
    - Empilha a `TelaIntervalo(aoSair: pop)`.
    - Na volta, zera `rodadasJogadas` e começa a rodada no modo escolhido.
  - O tooltip `Jogadores` substitui a tela pela `TelaJogadores`. O tooltip `Configurações` empilha a
    `TelaConfiguracoes`.
- **`TelaIntervalo`:**
  - Ao abrir, chama `manterTelaAcesa(true)`; ao sair, `manterTelaAcesa(false)`.
  - Um `Timer.periodic` de 1 s recalcula `tempoRestante(fim, agora())`.
  - Quando chega a zero, chama `efeitos.fimIntervalo()` uma única vez e troca o botão `Pular intervalo` por
    `Voltar ao jogo`.
  - Os dois botões chamam `salvarFimIntervalo(null)` e depois `aoSair()`.
  - Um `PopScope(canPop: false)` bloqueia o voltar do Android.
- **`TelaConfiguracoes`:** − e + entre 1 e 30, e salva a cada mudança.

- [ ] **Passo 1: escrever os testes que falham** em `test/fluxo_test.dart`.
  - **Preparação:**
    - `SharedPreferences.setMockInitialValues(...)`, depois `Preferencias.carregar()`.
    - Um relógio falso `var agora = DateTime(2026, 12, 7, 20)`.
    - `Ambiente(preferencias: ..., efeitos: Efeitos.silencioso(), aleatorio: Fixo(24), agora: () => agora)`.
    - Um mock do `canalTela` que grava os argumentos em `chamadas`, via
      `TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler`.
  - **Testes:**
    - `intervalo depois de 3 rodadas por jogador`:
      - `Quantos jogadores?` e `4`. Tocar `Menos` três vezes → `2`.
      - `Começar` → `Rodada 1 de 6 até o intervalo`.
      - Seis vezes: tocar `25` e depois `Nova rodada`. Depois disso: `Intervalo`, `05:00` e
        `6 rodadas jogadas. Hora de respirar!`; `chamadas` termina em `true`.
      - `await tester.binding.handlePopRoute()` → continua em `Intervalo`.
      - `agora = agora.add(5 min)` e `pump(1s)` → `Fim do intervalo!`, `00:00` e `Voltar ao jogo`.
      - Tocar `Voltar ao jogo` → `1 a 50` e `Rodada 1 de 6 até o intervalo`; `chamadas.last == false` e
        `fimIntervalo == null`.
    - `voltar depois do fim mostra 00:00`: dentro do intervalo, `agora = agora.add(20 min)` e `pump(1s)` →
      `00:00`, `Voltar ao jogo`, sem `-`.
    - `app reaberto no meio do intervalo`:
      - Preferência `fim_intervalo_ms` = agora + 2 min → abre em `Intervalo` com `02:00`.
      - `Pular intervalo` → `Quantos jogadores?`
    - `app reaberto com intervalo vencido`: `fim_intervalo_ms` = agora − 1 min → abre em `Quantos jogadores?` e
      `fimIntervalo == null`.
    - `configurações`: no jogo, tocar `Configurações`, depois `Mais` → `6 min`; `minutosIntervalo == 6`.
    - `trocar jogadores zera a contagem`:
      - Com 2 jogadores, uma rodada (`25` e `Nova rodada`) → `Rodada 2 de 6`.
      - Tocar `Jogadores`, depois `Começar` → `Rodada 1 de 6`.
  - Atualizar `test/jogo_test.dart` para o `Ambiente` novo e para `TelaJogo(jogadores: 4)`. Esses testes montam
    `MaterialApp(home: TelaJogo(...))` direto.
- [ ] **Passo 2:** `flutter test test/fluxo_test.dart`. Esperado: FALHA.
- [ ] **Passo 3:** implementar o canal, o Kotlin, as três telas e a integração no jogo e no `main.dart`. O `main`
  carrega `Preferencias` antes do `runApp` (`WidgetsFlutterBinding.ensureInitialized()`).
- [ ] **Passo 4:** `flutter test && flutter analyze`. Esperado: todos passam e `No issues found!`
- [ ] **Passo 5: conferir no emulador.**
  - Subir o emulador em background: `~/Android/Sdk/emulator/emulator -avd Pixel_3a_API_34`.
  - `flutter build apk --debug`, depois `adb install -r build/app/outputs/flutter-apk/app-debug.apk`, depois
    `adb shell am start -n dev.gsubp.emprensadinho/.MainActivity`.
  - Pelo `adb shell input tap` e pelas capturas de tela:
    - 2 jogadores e duração de 1 min.
    - Jogar 6 rodadas.
    - No intervalo, `adb shell dumpsys window windows | grep -c KEEP_SCREEN_ON` dá pelo menos 1.
    - Esperar o fim → `Voltar ao jogo` aparece e o som toca, conferido pelo `logcat` do audioplayers.
    - Num novo intervalo, `adb shell input keyevent 26` (apaga a tela), esperar 30 s, `keyevent 26` e
      desbloquear → o tempo restante está correto.
    - Depois de sair do intervalo, `grep -c KEEP_SCREEN_ON` volta a 0.
- [ ] **Passo 6: commitar e fechar a feature.**
  - Commit `feat: jogadores, intervalo e configurações`.
  - Fechar a feature `jogadores-intervalo` com o título `feat: intervalo a cada 3 rodadas por jogador`.

### Tarefa 7: assinatura e publicação do APK (feature `release-apk`)

**Arquivos:**
- Criar: `.github/workflows/release.yml`
- Modificar: `android/app/build.gradle.kts` (assinatura), `README.md` (download e instalação), `CLAUDE.md` (release)

**Interfaces:**
- Produz: `android/key.properties` (fora do git) com `storeFile` (caminho absoluto), `storePassword`, `keyAlias` e
  `keyPassword`.
- **`build.gradle.kts`:** o tipo `release` usa essa assinatura quando o arquivo existe. Senão, usa a de debug e avisa
  com `logger.warn`.
- **Secrets:** `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS` e `ANDROID_KEY_PASSWORD`.

- [ ] **Passo 1:** `git flow feature start release-apk`
- [ ] **Passo 2: gerar a chave uma vez, sem mostrar a senha em nenhuma saída.**
  - Criar a senha com `umask 077; openssl rand -base64 24 > ~/.android/emprensadinho-release.senha`.
  - Rodar `keytool -genkeypair -keystore ~/.android/emprensadinho-release.jks -storetype PKCS12 -alias emprensadinho -keyalg RSA -keysize 4096 -validity 36500 -dname "CN=Emprensadinho" -storepass:file ~/.android/emprensadinho-release.senha`.
  - Escrever o `android/key.properties` lendo a senha do arquivo. A senha da chave é a mesma da store (PKCS12).
  - Conferir: `git check-ignore android/key.properties` imprime o caminho.
- [ ] **Passo 3: cadastrar os secrets sem passar valores na linha de comando.**
  - `base64 -w0 ~/.android/emprensadinho-release.jks | gh secret set ANDROID_KEYSTORE_BASE64 -R gsubp/emprensadinho`
  - `gh secret set ANDROID_KEYSTORE_PASSWORD -R gsubp/emprensadinho < ~/.android/emprensadinho-release.senha`
  - O mesmo arquivo vai para `ANDROID_KEY_PASSWORD`, e `printf emprensadinho | gh secret set ANDROID_KEY_ALIAS ...`.
  - Conferir: `gh secret list -R gsubp/emprensadinho` mostra os 4.
- [ ] **Passo 4:** configurar a assinatura no `build.gradle.kts` e depois
  `flutter build apk --release --build-name=0.0.1 --build-number=1`.
  - Conferir: `~/Android/Sdk/build-tools/36.1.0/apksigner verify --print-certs build/app/outputs/flutter-apk/app-release.apk | grep "certificate DN"`
    mostra `CN=Emprensadinho`.
- [ ] **Passo 5: escrever o `.github/workflows/release.yml`:**
  ```yaml
  name: Release
  on:
    push:
      tags: ['v*']
  permissions:
    contents: write
  jobs:
    apk:
      runs-on: ubuntu-latest
      steps:
        - uses: actions/checkout@v7
        - uses: actions/setup-java@v6
          with: { distribution: temurin, java-version: '17' }
        - uses: subosito/flutter-action@v2
          with: { flutter-version: '3.41.4', channel: stable, cache: true }
        - run: flutter pub get
        - run: flutter analyze
        - run: flutter test
        - name: Chave de assinatura
          run: |
            echo "${{ secrets.ANDROID_KEYSTORE_BASE64 }}" | base64 -d > "$RUNNER_TEMP/release.jks"
            printf 'storeFile=%s\nstorePassword=%s\nkeyAlias=%s\nkeyPassword=%s\n' "$RUNNER_TEMP/release.jks" \
              "${{ secrets.ANDROID_KEYSTORE_PASSWORD }}" "${{ secrets.ANDROID_KEY_ALIAS }}" "${{ secrets.ANDROID_KEY_PASSWORD }}" \
              > android/key.properties
        - name: APK
          run: |
            VERSAO="${GITHUB_REF_NAME#v}"; IFS=. read -r X Y Z <<< "$VERSAO"
            flutter build apk --release --build-name="$VERSAO" --build-number=$((X*10000 + Y*100 + Z))
            mv build/app/outputs/flutter-apk/app-release.apk "emprensadinho-$GITHUB_REF_NAME.apk"
        - run: gh release create "$GITHUB_REF_NAME" "emprensadinho-$GITHUB_REF_NAME.apk" --title "$GITHUB_REF_NAME" --generate-notes
          env: { GH_TOKEN: '${{ github.token }}' }
  ```
- [ ] **Passo 6: atualizar o `README.md` e o `CLAUDE.md`.**
  - **README, seção "Baixar e instalar":**
    - O link `https://github.com/gsubp/emprensadinho/releases/latest`.
    - Baixar o `.apk` e permitir "instalar apps desconhecidos" para o navegador ou o WhatsApp.
    - Para atualizar, instalar o APK novo por cima, sem desinstalar.
  - **CLAUDE.md, seção de release:**
    - Onde ficam a chave e a senha (`~/.android/`).
    - O backup é responsabilidade do usuário.
    - O workflow roda na tag.
    - O `versionCode` é `X*10000+Y*100+Z`.
- [ ] **Passo 7: commitar e fechar a feature.**
  - `git status`. Esperado: sem `key.properties`, `.jks` ou `.senha`.
  - Commit `ci: APK assinado no release da tag`.
  - Fechar a feature `release-apk` com o título `ci: publicar o APK no GitHub Releases`.

### Tarefa 8: release 1.0.0

**Arquivos:**
- Modificar: `pubspec.yaml` (`version: 1.0.0+10000`)

- [ ] **Passo 1: abrir e fechar o release.**
  - `git flow release start 1.0.0`, ajustar a versão e fazer o commit `chore: versão 1.0.0`.
  - `git flow release finish -m "1.0.0 - primeira versão" 1.0.0`
- [ ] **Passo 2:** `git push origin main develop --tags` e depois
  `gh run watch -R gsubp/emprensadinho $(gh run list -R gsubp/emprensadinho -w Release -L 1 --json databaseId -q '.[0].databaseId')`.
  Esperado: sucesso.
- [ ] **Passo 3: conferir o APK publicado.**
  - `gh release view v1.0.0 -R gsubp/emprensadinho --json assets -q '.assets[].name'`. Esperado:
    `emprensadinho-v1.0.0.apk`.
  - Baixar com `gh release download v1.0.0 -R gsubp/emprensadinho -D <pasta temporária>`.
  - Comparar o SHA-256 do certificado:
    - `apksigner verify --print-certs` no APK baixado;
    - `keytool -list -v -keystore ~/.android/emprensadinho-release.jks -storepass:file ~/.android/emprensadinho-release.senha | grep SHA256`.
    - Esperado: o mesmo SHA-256 nos dois.
  - `aapt2 dump badging` mostra `versionCode='10000'` e `versionName='1.0.0'`.
- [ ] **Passo 4:** desinstalar a versão de debug no emulador e instalar o APK baixado
  (`adb uninstall dev.gsubp.emprensadinho; adb install <apk>`). Abrir e jogar uma rodada.
- [ ] **Passo 5:** dizer ao usuário o link de download e **pedir para ele fazer backup** de
  `~/.android/emprensadinho-release.jks` e `~/.android/emprensadinho-release.senha`. Sem eles, não dá para atualizar
  o app nos celulares dos amigos.

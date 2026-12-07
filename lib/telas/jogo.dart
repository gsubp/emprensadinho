import 'package:flutter/material.dart';

import '../ambiente.dart';
import '../jogo/intervalo.dart';
import '../jogo/regras.dart';
import '../tema.dart';
import 'configuracoes.dart';
import 'intervalo.dart';
import 'jogadores.dart';

const _colunas = 5;

class TelaJogo extends StatefulWidget {
  const TelaJogo({super.key, required this.ambiente, required this.jogadores});

  final Ambiente ambiente;
  final int jogadores;

  @override
  State<TelaJogo> createState() => _TelaJogoState();
}

class _TelaJogoState extends State<TelaJogo> {
  late Rodada _rodada;

  /// Rodadas que terminaram desde o começo ou desde o último intervalo. Rodada abandonada não conta.
  int _rodadasJogadas = 0;

  /// Quando o número foi escondido: o segundo toque do mesmo gesto não pode virar palpite no próprio número.
  DateTime? _escondidoEm;
  static const _folgaDepoisDeEsconder = Duration(milliseconds: 500);

  @override
  void initState() {
    super.initState();
    _comecar(Modo.sortear);
  }

  void _comecar(Modo modo) {
    setState(() => _rodada = novaRodada(modo, widget.ambiente.aleatorio));
    if (modo == Modo.sortear) widget.ambiente.efeitos.inicio();
  }

  void _tocar(int n) {
    final atual = _rodada;
    final efeitos = widget.ambiente.efeitos;
    if (atual.situacao == Situacao.escondendo) {
      final proxima = esconder(atual, n);
      if (identical(proxima, atual)) return;
      _escondidoEm = widget.ambiente.agora();
      setState(() => _rodada = proxima);
      efeitos.inicio();
      return;
    }
    final escondidoEm = _escondidoEm;
    if (escondidoEm != null && widget.ambiente.agora().difference(escondidoEm) < _folgaDepoisDeEsconder) return;
    // Toque repetido ou em número fechado devolve a mesma rodada: não conta palpite.
    final proxima = palpitar(atual, n);
    if (identical(proxima, atual)) return;
    setState(() {
      _rodada = proxima;
      if (acabou(proxima)) _rodadasJogadas++;
    });
    if (acabou(proxima)) {
      efeitos.derrota();
      _mostrarResultado();
    } else {
      efeitos.palpite();
    }
  }

  Future<void> _mostrarResultado() async {
    final modo = await showModalBottomSheet<Modo>(
      context: context,
      isDismissible: false,
      enableDrag: false,
      isScrollControlled: true,
      builder: (_) => _Resultado(rodada: _rodada),
    );
    if (!mounted) return;
    if (horaDoIntervalo(rodadasJogadas: _rodadasJogadas, jogadores: widget.jogadores)) {
      await _intervalo();
      if (!mounted) return;
    }
    _comecar(modo ?? _rodada.modo); // voltar do Android = mesmo modo
  }

  Future<void> _intervalo() async {
    final ambiente = widget.ambiente;
    final fim = ambiente.agora().add(Duration(minutes: ambiente.preferencias.minutosIntervalo));
    await ambiente.preferencias.salvarFimIntervalo(fim); // sobrevive ao app fechado
    if (!mounted) return;
    final jogadas = _rodadasJogadas;
    setState(() => _rodadasJogadas = 0);
    final navegador = Navigator.of(context);
    await navegador.push(
      MaterialPageRoute<void>(
        builder: (_) => TelaIntervalo(ambiente: ambiente, fim: fim, rodadasJogadas: jogadas, aoSair: navegador.pop),
      ),
    );
  }

  /// Pergunta antes de jogar fora uma rodada com palpites.
  Future<bool> _podeAbandonar() async {
    if (_rodada.situacao != Situacao.jogando || _rodada.palpites == 0) return true;
    final abandonar = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _Confirmacao(),
    );
    return abandonar == true;
  }

  Future<void> _trocarModo(Modo modo) async {
    if (!await _podeAbandonar() || !mounted) return;
    _comecar(modo);
  }

  Future<void> _trocarJogadores() async {
    if (!await _podeAbandonar() || !mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => TelaJogadores(ambiente: widget.ambiente)),
    );
  }

  void _abrirConfiguracoes() => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => TelaConfiguracoes(ambiente: widget.ambiente)),
      );

  void _mostrarRegras() => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (_) => const _Regras(),
      );

  @override
  Widget build(BuildContext context) {
    final r = _rodada;
    final soResta = r.situacao == Situacao.jogando && r.modo == Modo.sortear && restantes(r) == 1;
    final titulo = switch (r.situacao) {
      Situacao.escondendo => 'Hora de esconder',
      _ when soResta => 'Só resta o ${r.menor}',
      _ => '${r.menor} a ${r.maior}',
    };
    final dica = switch (r.situacao) {
      Situacao.escondendo => 'Escolha um número escondido dos outros.',
      _ when soResta => 'Agora não tem saída: toque nele.',
      _ when r.palpites > 0 => '${restantes(r)} números ainda em jogo.',
      _ => r.modo == Modo.sortear
          ? 'Já sorteei um número. Passe o celular e boa sorte!'
          : 'Pronto, está escondido. Passe o celular.',
    };

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _topo(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(titulo, style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w800)),
                    ),
                    Text(
                      dica,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 15, color: Cores.textoApagado),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(child: _grade()),
              const SizedBox(height: 8),
              _rodape(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _topo() {
    final rodada = acabou(_rodada) ? _rodadasJogadas : _rodadasJogadas + 1;
    return Row(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Text(
              'Rodada $rodada de ${rodadasAteIntervalo(widget.jogadores)} até o intervalo',
              style: const TextStyle(fontSize: 13, color: Cores.textoApagado),
            ),
          ),
        ),
        IconButton(tooltip: 'Jogadores', onPressed: _trocarJogadores, icon: const Icon(Icons.group_outlined)),
        IconButton(
          tooltip: 'Configurações',
          onPressed: _abrirConfiguracoes,
          icon: const Icon(Icons.settings_outlined),
        ),
      ],
    );
  }

  Widget _grade() => Column(
        children: [
          for (var linha = 0; linha < ultimoNumero ~/ _colunas; linha++)
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [for (var col = 1; col <= _colunas; col++) _celula(linha * _colunas + col)],
              ),
            ),
        ],
      );

  Widget _celula(int n) {
    final aberta = !acabou(_rodada) && aberto(_rodada, n);
    final (fundo, texto) = !aberta
        ? (Cores.fechada, Cores.textoFechada)
        : _rodada.situacao == Situacao.escondendo
            ? (Cores.destaque, Cores.textoDestaque)
            : (Cores.aberta, Cores.textoAberta);
    return Expanded(
      child: Semantics(
        button: true,
        enabled: aberta,
        // O alvo de toque é a casa inteira, com o espaço entre as células, para ficar o maior possível.
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _tocar(n),
          child: Padding(
            padding: const EdgeInsets.all(3),
            child: AnimatedScale(
              scale: aberta ? 1 : 0.86,
              duration: const Duration(milliseconds: 200),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                alignment: Alignment.center,
                decoration: BoxDecoration(color: fundo, borderRadius: BorderRadius.circular(12)),
                child: Text('$n', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: texto)),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _rodape() {
    Widget botaoModo(Modo modo, String rotulo, IconData icone) {
      final atual = _rodada.modo == modo;
      void aoTocar() => _trocarModo(modo);
      return Expanded(
        child: atual
            ? FilledButton.icon(onPressed: aoTocar, icon: Icon(icone), label: Text(rotulo))
            : OutlinedButton.icon(onPressed: aoTocar, icon: Icon(icone), label: Text(rotulo)),
      );
    }

    return Row(
      children: [
        botaoModo(Modo.sortear, 'Sortear', Icons.shuffle),
        const SizedBox(width: 8),
        botaoModo(Modo.escolher, 'Escolher', Icons.touch_app),
        const SizedBox(width: 4),
        IconButton(
          tooltip: 'Como funciona',
          iconSize: 28,
          constraints: const BoxConstraints(minWidth: 52, minHeight: 52),
          onPressed: _mostrarRegras,
          icon: const Icon(Icons.info_outline),
        ),
      ],
    );
  }
}

/// Moldura comum dos sheets: rolável, para caber em tela pequena.
class _Folha extends StatelessWidget {
  const _Folha({required this.filhos});

  final List<Widget> filhos;

  @override
  Widget build(BuildContext context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: filhos,
          ),
        ),
      );
}

const _tituloFolha = TextStyle(fontSize: 26, fontWeight: FontWeight.w800);
const _textoFolha = TextStyle(fontSize: 16, color: Cores.textoApagado, height: 1.35);

class _Resultado extends StatelessWidget {
  const _Resultado({required this.rodada});

  final Rodada rodada;

  @override
  Widget build(BuildContext context) {
    final secreto = rodada.secreto;
    final achou = rodada.situacao == Situacao.achou;
    final outro = rodada.modo == Modo.sortear ? Modo.escolher : Modo.sortear;
    final p = rodada.palpites;
    return _Folha(
      filhos: [
        Center(
          child: Container(
            width: 112,
            height: 112,
            alignment: Alignment.center,
            decoration: const BoxDecoration(color: Cores.perdeu, shape: BoxShape.circle),
            child: Text(
              '$secreto',
              style: const TextStyle(fontSize: 52, fontWeight: FontWeight.w900, color: Cores.textoPerdeu),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(achou ? 'Achou o número!' : 'Emprensado!', textAlign: TextAlign.center, style: _tituloFolha),
        const SizedBox(height: 8),
        Text(
          achou
              ? 'O $secreto era o número! Quem tocou nele paga a prenda.'
              : 'Ninguém tocou no $secreto e a faixa fechou nele. Quem escondeu paga a prenda.',
          textAlign: TextAlign.center,
          style: _textoFolha,
        ),
        Text(
          p == 1 ? '1 palpite nesta rodada.' : '$p palpites nesta rodada.',
          textAlign: TextAlign.center,
          style: _textoFolha,
        ),
        if (achou && rodada.modo == Modo.escolher)
          const Text(
            'Quem perdeu esconde o número da próxima rodada.',
            textAlign: TextAlign.center,
            style: _textoFolha,
          ),
        const SizedBox(height: 20),
        FilledButton(onPressed: () => Navigator.pop(context, rodada.modo), child: const Text('Nova rodada')),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: () => Navigator.pop(context, outro),
          child: Text(outro == Modo.escolher ? 'Mudar para Escolher' : 'Mudar para Sortear'),
        ),
      ],
    );
  }
}

class _Confirmacao extends StatelessWidget {
  const _Confirmacao();

  @override
  Widget build(BuildContext context) => _Folha(
        filhos: [
          const Text('Abandonar a rodada?', style: _tituloFolha),
          const SizedBox(height: 8),
          const Text('Os palpites desta rodada serão perdidos.', style: _textoFolha),
          const SizedBox(height: 20),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Abandonar')),
          const SizedBox(height: 8),
          OutlinedButton(onPressed: () => Navigator.pop(context, false), child: const Text('Continuar')),
        ],
      );
}

class _Regras extends StatelessWidget {
  const _Regras();

  @override
  Widget build(BuildContext context) => _Folha(
        filhos: [
          const Text('Como funciona', style: _tituloFolha),
          const SizedBox(height: 12),
          const Text(
            'Tem um número escondido entre 1 e 50. Na sua vez, toque num número. Se não for o escondido, a faixa '
            'fecha até ele e o celular passa para o próximo. Quem tocar no escondido paga a prenda.',
            style: _textoFolha,
          ),
          const SizedBox(height: 12),
          const Text('Sortear: o celular esconde o número e ninguém sabe qual é.', style: _textoFolha),
          const SizedBox(height: 8),
          const Text(
            'Escolher: alguém esconde o número sem os outros verem. Se a faixa fechar até sobrar só ele, quem '
            'escondeu paga a prenda.',
            style: _textoFolha,
          ),
          const SizedBox(height: 20),
          FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Fechar')),
        ],
      );
}

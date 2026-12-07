import 'package:flutter/material.dart';

import '../ambiente.dart';
import '../jogo/intervalo.dart';
import '../tema.dart';
import 'jogo.dart';

class TelaJogadores extends StatefulWidget {
  const TelaJogadores({super.key, required this.ambiente});

  final Ambiente ambiente;

  @override
  State<TelaJogadores> createState() => _TelaJogadoresState();
}

class _TelaJogadoresState extends State<TelaJogadores> {
  late int _jogadores = widget.ambiente.preferencias.jogadores;

  Future<void> _comecar() async {
    await widget.ambiente.preferencias.salvarJogadores(_jogadores);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => TelaJogo(ambiente: widget.ambiente, jogadores: _jogadores)),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(),
                const Text(
                  'Quantos jogadores?',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 24),
                Contador(
                  valor: '$_jogadores',
                  aoMenos: _jogadores > minJogadores ? () => setState(() => _jogadores--) : null,
                  aoMais: _jogadores < maxJogadores ? () => setState(() => _jogadores++) : null,
                ),
                const SizedBox(height: 16),
                Text(
                  'Intervalo a cada ${rodadasAteIntervalo(_jogadores)} rodadas ($rodadasPorJogador por jogador).',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, color: Cores.textoApagado),
                ),
                const Spacer(),
                FilledButton(onPressed: _comecar, child: const Text('Começar')),
              ],
            ),
          ),
        ),
      );
}

/// Valor com botões − e + (nulo desliga o botão). Usado em Jogadores e Configurações.
class Contador extends StatelessWidget {
  const Contador({super.key, required this.valor, required this.aoMenos, required this.aoMais, this.tamanho = 72});

  final String valor;
  final VoidCallback? aoMenos;
  final VoidCallback? aoMais;
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    final estilo = IconButton.styleFrom(minimumSize: const Size(64, 64));
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton.filledTonal(
          tooltip: 'Menos',
          style: estilo,
          iconSize: 32,
          onPressed: aoMenos,
          icon: const Icon(Icons.remove),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 128),
          child: Text(
            valor,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: tamanho, fontWeight: FontWeight.w900),
          ),
        ),
        IconButton.filledTonal(
          tooltip: 'Mais',
          style: estilo,
          iconSize: 32,
          onPressed: aoMais,
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}

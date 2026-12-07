import 'dart:async';

import 'package:flutter/material.dart';

import '../ambiente.dart';
import '../jogo/intervalo.dart';
import '../tela_acesa.dart';
import '../tema.dart';

class TelaIntervalo extends StatefulWidget {
  const TelaIntervalo({
    super.key,
    required this.ambiente,
    required this.fim,
    required this.aoSair,
    this.rodadasJogadas,
  });

  final Ambiente ambiente;
  final DateTime fim;
  final VoidCallback aoSair;

  /// Nulo quando o app foi reaberto no meio do intervalo.
  final int? rodadasJogadas;

  @override
  State<TelaIntervalo> createState() => _TelaIntervaloState();
}

class _TelaIntervaloState extends State<TelaIntervalo> {
  late Duration _restante;
  late final Timer _relogio;
  bool _avisou = false;
  bool _saindo = false;

  bool get _acabou => _restante == Duration.zero;

  @override
  void initState() {
    super.initState();
    manterTelaAcesa(true);
    // O tempo vem sempre da hora de término: tela apagada ou app em segundo plano não atrasam a contagem.
    _restante = tempoRestante(widget.fim, widget.ambiente.agora());
    _relogio = Timer.periodic(const Duration(seconds: 1), (_) => _atualizar());
    _avisarSeAcabou();
  }

  void _atualizar() {
    setState(() => _restante = tempoRestante(widget.fim, widget.ambiente.agora()));
    _avisarSeAcabou();
  }

  void _avisarSeAcabou() {
    if (!_acabou || _avisou) return;
    _avisou = true;
    _relogio.cancel();
    widget.ambiente.efeitos.fimIntervalo();
  }

  Future<void> _sair() async {
    if (_saindo) return; // toque duplo no botão não pode sair duas vezes
    _saindo = true;
    await widget.ambiente.preferencias.salvarFimIntervalo(null);
    widget.aoSair();
  }

  @override
  void dispose() {
    _relogio.cancel();
    manterTelaAcesa(false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rodadas = widget.rodadasJogadas;
    return PopScope(
      canPop: false, // o voltar do Android não sai do intervalo: é preciso pular
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(),
                Text(
                  _acabou ? 'Fim do intervalo!' : 'Intervalo',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 16),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    formatarTempo(_restante),
                    style: TextStyle(
                      fontSize: 88,
                      fontWeight: FontWeight.w900,
                      fontFeatures: const [FontFeature.tabularFigures()],
                      color: _acabou ? Cores.destaque : Cores.texto,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  rodadas == null ? 'Hora de respirar!' : '$rodadas rodadas jogadas. Hora de respirar!',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, color: Cores.textoApagado),
                ),
                const Spacer(),
                _acabou
                    ? FilledButton(onPressed: _sair, child: const Text('Voltar ao jogo'))
                    : OutlinedButton(onPressed: _sair, child: const Text('Pular intervalo')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../ambiente.dart';
import '../jogo/intervalo.dart';
import 'jogadores.dart';

class TelaConfiguracoes extends StatefulWidget {
  const TelaConfiguracoes({super.key, required this.ambiente});

  final Ambiente ambiente;

  @override
  State<TelaConfiguracoes> createState() => _TelaConfiguracoesState();
}

class _TelaConfiguracoesState extends State<TelaConfiguracoes> {
  late int _minutos = widget.ambiente.preferencias.minutosIntervalo;

  void _mudar(int minutos) {
    setState(() => _minutos = minutos);
    widget.ambiente.preferencias.salvarMinutosIntervalo(minutos);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Configurações')),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Duração do intervalo', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: 16),
                Contador(
                  valor: '$_minutos min',
                  tamanho: 36,
                  aoMenos: _minutos > minMinutos ? () => _mudar(_minutos - 1) : null,
                  aoMais: _minutos < maxMinutos ? () => _mudar(_minutos + 1) : null,
                ),
              ],
            ),
          ),
        ),
      );
}

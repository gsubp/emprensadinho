import 'dart:math';

import 'package:flutter/material.dart';

import 'ambiente.dart';
import 'efeitos.dart';
import 'preferencias.dart';
import 'tema.dart';
import 'telas/intervalo.dart';
import 'telas/jogadores.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferencias = await Preferencias.carregar();
  runApp(EmprensadinhoApp(
    ambiente: Ambiente(preferencias: preferencias, efeitos: Efeitos(), aleatorio: Random()),
  ));
}

class EmprensadinhoApp extends StatefulWidget {
  const EmprensadinhoApp({super.key, required this.ambiente});

  final Ambiente ambiente;

  @override
  State<EmprensadinhoApp> createState() => _EmprensadinhoAppState();
}

class _EmprensadinhoAppState extends State<EmprensadinhoApp> {
  /// Término de um intervalo que ainda corria quando o app foi fechado.
  DateTime? _fimPendente;

  @override
  void initState() {
    super.initState();
    final preferencias = widget.ambiente.preferencias;
    final fim = preferencias.fimIntervalo;
    if (fim == null) return;
    if (fim.isAfter(widget.ambiente.agora())) {
      _fimPendente = fim;
    } else {
      preferencias.salvarFimIntervalo(null); // venceu com o app fechado
    }
  }

  @override
  Widget build(BuildContext context) {
    final ambiente = widget.ambiente;
    final fim = _fimPendente;
    return MaterialApp(
      title: 'Emprensadinho',
      debugShowCheckedModeBanner: false,
      theme: temaEmprensadinho(),
      home: fim == null
          ? TelaJogadores(ambiente: ambiente)
          : Builder(
              builder: (context) => TelaIntervalo(
                ambiente: ambiente,
                fim: fim,
                aoSair: () => Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(builder: (_) => TelaJogadores(ambiente: ambiente)),
                ),
              ),
            ),
    );
  }
}

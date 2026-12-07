import 'dart:math';

import 'package:flutter/material.dart';

import 'ambiente.dart';
import 'efeitos.dart';
import 'tema.dart';
import 'telas/jogo.dart';

void main() {
  runApp(EmprensadinhoApp(ambiente: Ambiente(efeitos: Efeitos(), aleatorio: Random())));
}

class EmprensadinhoApp extends StatelessWidget {
  const EmprensadinhoApp({super.key, required this.ambiente});

  final Ambiente ambiente;

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Emprensadinho',
        debugShowCheckedModeBanner: false,
        theme: temaEmprensadinho(),
        home: TelaJogo(ambiente: ambiente),
      );
}

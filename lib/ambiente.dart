import 'dart:math';

import 'efeitos.dart';

/// O que as telas usam de fora: os testes trocam por versões falsas.
class Ambiente {
  const Ambiente({required this.efeitos, required this.aleatorio});

  final Efeitos efeitos;
  final Random aleatorio;
}

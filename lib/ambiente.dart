import 'dart:math';

import 'efeitos.dart';
import 'preferencias.dart';

/// O que as telas usam de fora: os testes trocam por versões falsas.
class Ambiente {
  const Ambiente({
    required this.preferencias,
    required this.efeitos,
    required this.aleatorio,
    this.agora = DateTime.now,
  });

  final Preferencias preferencias;
  final Efeitos efeitos;
  final Random aleatorio;
  final DateTime Function() agora;
}

import 'dart:math';

import 'package:emprensadinho/jogo/regras.dart';

/// `Random` previsível: `nextInt(ultimoNumero)` devolve sempre [valor].
class Fixo implements Random {
  Fixo(this.valor);

  final int valor;

  @override
  int nextInt(int max) {
    if (max != ultimoNumero) throw ArgumentError('esperava nextInt($ultimoNumero), veio nextInt($max)');
    return valor;
  }

  @override
  bool nextBool() => throw UnimplementedError();

  @override
  double nextDouble() => throw UnimplementedError();
}

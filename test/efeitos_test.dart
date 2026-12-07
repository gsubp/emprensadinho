import 'dart:io';

import 'package:emprensadinho/efeitos.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('os quatro sons existem', () {
    for (final nome in ['inicio.wav', 'palpite.wav', 'derrota.mp3', 'fim_intervalo.wav']) {
      final arquivo = File('assets/sons/$nome');
      expect(arquivo.existsSync(), isTrue, reason: nome);
      expect(arquivo.lengthSync(), greaterThan(1024), reason: nome);
    }
  });

  testWidgets('silencioso não chama plataforma', (tester) async {
    final efeitos = Efeitos.silencioso();
    await efeitos.inicio();
    await efeitos.palpite();
    await efeitos.derrota();
    await efeitos.fimIntervalo();
  });
}

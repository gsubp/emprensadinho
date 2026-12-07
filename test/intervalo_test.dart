import 'package:emprensadinho/jogo/intervalo.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('3 rodadas por jogador', () {
    expect(rodadasAteIntervalo(5), 15);
    expect(rodadasAteIntervalo(4), 12);
    expect(rodadasAteIntervalo(2), 6);
  });

  test('hora do intervalo quando completa as rodadas', () {
    expect(horaDoIntervalo(rodadasJogadas: 14, jogadores: 5), isFalse);
    expect(horaDoIntervalo(rodadasJogadas: 15, jogadores: 5), isTrue);
  });

  test('tempo restante nunca é negativo', () {
    final fim = DateTime(2026, 12, 7, 20);
    expect(tempoRestante(fim, fim.add(const Duration(seconds: 1))), Duration.zero);
    expect(tempoRestante(fim, fim.subtract(const Duration(seconds: 90))), const Duration(seconds: 90));
  });

  test('formatar tempo em mm:ss arredondando o segundo para cima', () {
    expect(formatarTempo(const Duration(minutes: 5)), '05:00');
    expect(formatarTempo(const Duration(milliseconds: 59001)), '01:00');
    expect(formatarTempo(const Duration(milliseconds: 1)), '00:01');
    expect(formatarTempo(Duration.zero), '00:00');
    expect(formatarTempo(const Duration(minutes: 30)), '30:00');
  });
}

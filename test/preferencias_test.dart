import 'package:emprensadinho/preferencias.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('padrões', () async {
    SharedPreferences.setMockInitialValues({});
    final p = await Preferencias.carregar();
    expect(p.jogadores, 4);
    expect(p.minutosIntervalo, 5);
    expect(p.fimIntervalo, isNull);
  });

  test('ida e volta', () async {
    SharedPreferences.setMockInitialValues({});
    final p = await Preferencias.carregar();
    final fim = DateTime(2026, 12, 7, 20, 5);
    await p.salvarJogadores(7);
    await p.salvarMinutosIntervalo(10);
    await p.salvarFimIntervalo(fim);
    final deNovo = await Preferencias.carregar();
    expect(deNovo.jogadores, 7);
    expect(deNovo.minutosIntervalo, 10);
    expect(deNovo.fimIntervalo, fim);
  });

  test('valores corrompidos', () async {
    SharedPreferences.setMockInitialValues({'jogadores': 0, 'minutos_intervalo': 99});
    final p = await Preferencias.carregar();
    expect(p.jogadores, 2);
    expect(p.minutosIntervalo, 30);
  });

  test('apagar fim', () async {
    SharedPreferences.setMockInitialValues({});
    final p = await Preferencias.carregar();
    await p.salvarFimIntervalo(DateTime(2026, 12, 7, 20));
    await p.salvarFimIntervalo(null);
    expect(p.fimIntervalo, isNull);
    expect((await Preferencias.carregar()).fimIntervalo, isNull);
  });
}

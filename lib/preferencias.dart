import 'package:shared_preferences/shared_preferences.dart';

import 'jogo/intervalo.dart';

/// O que sobrevive ao app fechado. Valor fora da faixa (arquivo mexido) volta para dentro dela.
class Preferencias {
  Preferencias(this._p);

  final SharedPreferences _p;

  static Future<Preferencias> carregar() async => Preferencias(await SharedPreferences.getInstance());

  int get jogadores => (_p.getInt('jogadores') ?? jogadoresPadrao).clamp(minJogadores, maxJogadores);

  Future<void> salvarJogadores(int n) => _p.setInt('jogadores', n.clamp(minJogadores, maxJogadores));

  int get minutosIntervalo => (_p.getInt('minutos_intervalo') ?? minutosPadrao).clamp(minMinutos, maxMinutos);

  Future<void> salvarMinutosIntervalo(int m) => _p.setInt('minutos_intervalo', m.clamp(minMinutos, maxMinutos));

  DateTime? get fimIntervalo {
    final ms = _p.getInt('fim_intervalo_ms');
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  Future<void> salvarFimIntervalo(DateTime? fim) =>
      fim == null ? _p.remove('fim_intervalo_ms') : _p.setInt('fim_intervalo_ms', fim.millisecondsSinceEpoch);
}

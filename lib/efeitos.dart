import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

/// Som e vibração de cada momento do jogo. Uma falha de áudio ou de vibração é ignorada: o jogo continua.
class Efeitos {
  Efeitos() : _ligado = true;

  /// Não toca nem vibra (testes).
  Efeitos.silencioso() : _ligado = false;

  final bool _ligado;
  final _tocadores = <String, AudioPlayer>{};
  Future<void>? _semFoco;

  Future<void> inicio() => _efeito('inicio.wav', HapticFeedback.mediumImpact);

  Future<void> palpite() => _efeito('palpite.wav', HapticFeedback.lightImpact);

  Future<void> derrota() => _efeito('derrota.mp3', HapticFeedback.heavyImpact);

  Future<void> fimIntervalo() => _efeito('fim_intervalo.wav', HapticFeedback.heavyImpact);

  Future<void> _efeito(String som, Future<void> Function() vibrar) async {
    if (!_ligado) return;
    try {
      await vibrar();
      // Sem pedir o foco de áudio: a música de outro app no mesmo celular continua tocando. Vem antes de criar os
      // tocadores, que herdam esse contexto.
      await (_semFoco ??= AudioPlayer.global.setAudioContext(
        AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers).build(),
      ));
      var tocador = _tocadores[som];
      if (tocador == null) {
        // Criado na primeira vez, e não no construtor, porque o canal da plataforma só existe depois do runApp.
        tocador = _tocadores[som] = AudioPlayer();
        await tocador.setPlayerMode(PlayerMode.lowLatency);
      }
      await tocador.play(AssetSource('sons/$som'));
    } catch (_) {
      // Sem som ou sem vibração, o jogo segue.
    }
  }
}

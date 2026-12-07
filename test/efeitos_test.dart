import 'dart:io';

import 'package:emprensadinho/efeitos.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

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

  // test (e não testWidgets): o audioplayers faz E/S de verdade, que trava no relógio falso do testWidgets.
  test('o som não pausa a música de outros apps', () async {
    const canalGlobal = MethodChannel('xyz.luan/audioplayers.global');
    final mensageiro = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final contextos = <Object?>[];
    mensageiro.setMockMethodCallHandler(canalGlobal, (chamada) async {
      if (chamada.method == 'setAudioContext') contextos.add(chamada.arguments);
      return null;
    });
    addTearDown(() => mensageiro.setMockMethodCallHandler(canalGlobal, null));

    await Efeitos().palpite();

    expect(contextos, hasLength(1));
    expect((contextos.single as Map)['audioFocus'], 0); // AndroidAudioFocus.none: não pede o foco de áudio
  });
}

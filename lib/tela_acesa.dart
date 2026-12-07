import 'package:flutter/services.dart';

/// Canal com o `MainActivity`, que liga e desliga o `FLAG_KEEP_SCREEN_ON`.
const canalTela = MethodChannel('dev.gsubp.emprensadinho/tela');

Future<void> manterTelaAcesa(bool ligar) async {
  try {
    await canalTela.invokeMethod<void>('manterAcesa', ligar);
  } on PlatformException {
    // Sem a tela acesa o intervalo continua certo: o tempo vem da hora de término.
  } on MissingPluginException {
    // Idem.
  }
}

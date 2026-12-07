// Contas puras do intervalo: o relógio vem de fora.

const rodadasPorJogador = 3;
const minJogadores = 2, maxJogadores = 20, jogadoresPadrao = 4;
const minMinutos = 1, maxMinutos = 30, minutosPadrao = 5;

int rodadasAteIntervalo(int jogadores) => jogadores * rodadasPorJogador;

bool horaDoIntervalo({required int rodadasJogadas, required int jogadores}) =>
    rodadasJogadas >= rodadasAteIntervalo(jogadores);

Duration tempoRestante(DateTime fim, DateTime agora) {
  final falta = fim.difference(agora);
  return falta.isNegative ? Duration.zero : falta;
}

/// `mm:ss`, arredondando o segundo para cima: só mostra `00:00` quando acabou mesmo.
String formatarTempo(Duration d) {
  final segundos = d.isNegative ? 0 : (d.inMilliseconds + 999) ~/ 1000;
  String doisDigitos(int n) => n.toString().padLeft(2, '0');
  return '${doisDigitos(segundos ~/ 60)}:${doisDigitos(segundos % 60)}';
}

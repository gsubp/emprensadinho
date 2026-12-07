import 'package:emprensadinho/jogo/regras.dart';
import 'package:flutter_test/flutter_test.dart';

import 'apoio.dart';

Rodada sorteada(int secreto) => novaRodada(Modo.sortear, Fixo(secreto - 1));
Rodada escondida(int secreto) => esconder(novaRodada(Modo.escolher, Fixo(0)), secreto);

void main() {
  group('nova rodada', () {
    test('sortear começa jogando com a faixa inteira', () {
      final r = novaRodada(Modo.sortear, Fixo(24));
      expect(r.modo, Modo.sortear);
      expect(r.secreto, 25);
      expect(r.menor, 1);
      expect(r.maior, 50);
      expect(r.palpites, 0);
      expect(r.situacao, Situacao.jogando);
    });

    test('sorteio cobre de 1 a 50', () {
      expect(novaRodada(Modo.sortear, Fixo(0)).secreto, 1);
      expect(novaRodada(Modo.sortear, Fixo(49)).secreto, 50);
    });

    test('escolher começa escondendo sem secreto', () {
      final r = novaRodada(Modo.escolher, Fixo(0));
      expect(r.secreto, isNull);
      expect(r.situacao, Situacao.escondendo);
    });
  });

  group('esconder', () {
    test('grava o secreto e passa a jogar', () {
      final r = esconder(novaRodada(Modo.escolher, Fixo(0)), 30);
      expect(r.secreto, 30);
      expect(r.situacao, Situacao.jogando);
    });

    test('número fora da faixa não muda nada', () {
      final r = novaRodada(Modo.escolher, Fixo(0));
      expect(identical(esconder(r, 0), r), isTrue);
      expect(identical(esconder(r, 51), r), isTrue);
    });

    test('rodada já jogando não muda', () {
      final r = sorteada(25);
      expect(identical(esconder(r, 30), r), isTrue);
    });
  });

  group('palpitar', () {
    test('palpite abaixo sobe o menor', () {
      final r = palpitar(sorteada(25), 10);
      expect(r.menor, 11);
      expect(r.maior, 50);
      expect(r.palpites, 1);
      expect(r.situacao, Situacao.jogando);
    });

    test('palpite acima desce o maior', () {
      expect(palpitar(sorteada(25), 40).maior, 39);
    });

    test('acertar o secreto é achou', () {
      final r = palpitar(sorteada(25), 25);
      expect(r.situacao, Situacao.achou);
      expect(r.palpites, 1);
    });

    test('número já fechado não conta', () {
      final r = palpitar(sorteada(25), 10);
      expect(identical(palpitar(r, 5), r), isTrue);
    });

    test('rodada que acabou não aceita palpite', () {
      final r = palpitar(sorteada(25), 25);
      expect(identical(palpitar(r, 30), r), isTrue);
    });

    test('rodada escondendo não aceita palpite', () {
      final r = novaRodada(Modo.escolher, Fixo(0));
      expect(identical(palpitar(r, 30), r), isTrue);
    });
  });

  group('sobrou um', () {
    test('no sortear a rodada continua até tocarem nele', () {
      final r = palpitar(palpitar(sorteada(25), 24), 26);
      expect(r.situacao, Situacao.jogando);
      expect(restantes(r), 1);
      expect(palpitar(r, 25).situacao, Situacao.achou);
    });

    test('no escolher quem escondeu fica encurralado', () {
      expect(palpitar(palpitar(escondida(30), 29), 31).situacao, Situacao.encurralou);
      expect(palpitar(escondida(30), 29).situacao, Situacao.jogando);
    });
  });

  test('acabou só em achou e encurralou', () {
    expect(acabou(sorteada(25)), isFalse);
    expect(acabou(novaRodada(Modo.escolher, Fixo(0))), isFalse);
    expect(acabou(palpitar(sorteada(25), 25)), isTrue);
    expect(acabou(palpitar(palpitar(escondida(30), 29), 31)), isTrue);
  });

  test('aberto e restantes seguem a faixa', () {
    final r = palpitar(sorteada(25), 10);
    expect(aberto(r, 10), isFalse);
    expect(aberto(r, 11), isTrue);
    expect(aberto(r, 50), isTrue);
    expect(restantes(r), 40);
  });
}

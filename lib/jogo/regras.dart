import 'dart:math';

/// Regras puras da rodada: nada aqui conhece Flutter, relógio ou sorteio próprio.

enum Modo { sortear, escolher }

enum Situacao { escondendo, jogando, achou, encurralou }

const ultimoNumero = 50;

class Rodada {
  const Rodada({
    required this.modo,
    required this.menor,
    required this.maior,
    required this.secreto,
    required this.palpites,
    required this.situacao,
  });

  final Modo modo;
  final int menor;
  final int maior;
  final int? secreto;
  final int palpites;
  final Situacao situacao;

  Rodada _com({int? menor, int? maior, int? secreto, int? palpites, Situacao? situacao}) => Rodada(
        modo: modo,
        menor: menor ?? this.menor,
        maior: maior ?? this.maior,
        secreto: secreto ?? this.secreto,
        palpites: palpites ?? this.palpites,
        situacao: situacao ?? this.situacao,
      );
}

Rodada novaRodada(Modo modo, Random aleatorio) => Rodada(
      modo: modo,
      menor: 1,
      maior: ultimoNumero,
      secreto: modo == Modo.sortear ? aleatorio.nextInt(ultimoNumero) + 1 : null,
      palpites: 0,
      situacao: modo == Modo.sortear ? Situacao.jogando : Situacao.escondendo,
    );

bool aberto(Rodada r, int n) => n >= r.menor && n <= r.maior;

int restantes(Rodada r) => r.maior - r.menor + 1;

bool acabou(Rodada r) => r.situacao == Situacao.achou || r.situacao == Situacao.encurralou;

/// Jogada inválida devolve a mesma rodada (`identical`).
Rodada esconder(Rodada r, int n) {
  if (r.situacao != Situacao.escondendo || !aberto(r, n)) return r;
  return r._com(secreto: n, situacao: Situacao.jogando);
}

/// Jogada inválida devolve a mesma rodada (`identical`): é o que faz o toque duplo contar um palpite só.
Rodada palpitar(Rodada r, int n) {
  final secreto = r.secreto;
  if (r.situacao != Situacao.jogando || secreto == null || !aberto(r, n)) return r;
  final palpites = r.palpites + 1;
  if (n == secreto) return r._com(palpites: palpites, situacao: Situacao.achou);
  final proxima = n < secreto ? r._com(palpites: palpites, menor: n + 1) : r._com(palpites: palpites, maior: n - 1);
  if (proxima.modo == Modo.escolher && restantes(proxima) == 1) {
    return proxima._com(situacao: Situacao.encurralou);
  }
  return proxima;
}

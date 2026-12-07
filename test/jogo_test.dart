import 'package:emprensadinho/ambiente.dart';
import 'package:emprensadinho/efeitos.dart';
import 'package:emprensadinho/preferencias.dart';
import 'package:emprensadinho/tema.dart';
import 'package:emprensadinho/telas/jogo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'apoio.dart';

late DateTime agora;

Future<void> abrir(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
  agora = DateTime(2026, 12, 7, 20);
  final ambiente = Ambiente(
    preferencias: await Preferencias.carregar(),
    efeitos: Efeitos.silencioso(),
    aleatorio: Fixo(24), // secreto 25
    agora: () => agora,
  );
  await tester.pumpWidget(
    MaterialApp(theme: temaEmprensadinho(), home: TelaJogo(ambiente: ambiente, jogadores: 4)),
  );
  await tester.pumpAndSettle();
}

/// Um toque de gente: o relógio anda um segundo antes.
Future<void> tocar(WidgetTester tester, String texto) async {
  agora = agora.add(const Duration(seconds: 1));
  await tester.tap(find.text(texto));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('abre sorteando', (tester) async {
    await abrir(tester);
    expect(find.text('1 a 50'), findsOneWidget);
    expect(find.text('Já sorteei um número. Passe o celular e boa sorte!'), findsOneWidget);
  });

  testWidgets('palpite errado fecha a faixa', (tester) async {
    await abrir(tester);
    await tocar(tester, '10');
    expect(find.text('11 a 50'), findsOneWidget);
    expect(find.text('40 números ainda em jogo.'), findsOneWidget);
  });

  testWidgets('toque duplo conta um palpite', (tester) async {
    await abrir(tester);
    await tocar(tester, '10');
    await tocar(tester, '10');
    await tocar(tester, '25');
    expect(find.text('2 palpites nesta rodada.'), findsOneWidget);
  });

  testWidgets('achou', (tester) async {
    await abrir(tester);
    await tocar(tester, '25');
    expect(find.text('Achou o número!'), findsOneWidget);
    expect(find.text('O 25 era o número! Quem tocou nele paga a prenda.'), findsOneWidget);
    expect(find.text('1 palpite nesta rodada.'), findsOneWidget);
    await tocar(tester, 'Nova rodada');
    expect(find.text('Achou o número!'), findsNothing);
    expect(find.text('1 a 50'), findsOneWidget);
  });

  testWidgets('sobrou um no sortear', (tester) async {
    await abrir(tester);
    await tocar(tester, '24');
    await tocar(tester, '26');
    expect(find.text('Só resta o 25'), findsOneWidget);
    expect(find.text('Agora não tem saída: toque nele.'), findsOneWidget);
  });

  testWidgets('escolher e encurralar', (tester) async {
    await abrir(tester);
    await tocar(tester, 'Escolher');
    expect(find.text('Hora de esconder'), findsOneWidget);
    await tocar(tester, '30');
    expect(find.text('Pronto, está escondido. Passe o celular.'), findsOneWidget);
    await tocar(tester, '29');
    await tocar(tester, '31');
    expect(find.text('Emprensado!'), findsOneWidget);
    expect(find.text('Ninguém tocou no 30 e a faixa fechou nele. Quem escondeu paga a prenda.'), findsOneWidget);
    await tocar(tester, 'Mudar para Sortear');
    expect(find.text('1 a 50'), findsOneWidget);
    expect(find.text('Já sorteei um número. Passe o celular e boa sorte!'), findsOneWidget);
  });

  testWidgets('toque duplo ao esconder não entrega o número', (tester) async {
    await abrir(tester);
    await tocar(tester, 'Escolher');
    await tocar(tester, '30');
    await tester.tap(find.text('30')); // segundo toque do mesmo gesto, sem o relógio andar
    await tester.pumpAndSettle();
    expect(find.text('Achou o número!'), findsNothing);
    expect(find.text('Pronto, está escondido. Passe o celular.'), findsOneWidget);
    await tocar(tester, '30'); // depois, já é palpite de outro jogador
    expect(find.text('Achou o número!'), findsOneWidget);
  });

  testWidgets('confirma antes de abandonar', (tester) async {
    await abrir(tester);
    await tocar(tester, '10');
    await tocar(tester, 'Escolher');
    expect(find.text('Abandonar a rodada?'), findsOneWidget);
    expect(find.text('Os palpites desta rodada serão perdidos.'), findsOneWidget);
    await tocar(tester, 'Continuar');
    expect(find.text('Abandonar a rodada?'), findsNothing);
    expect(find.text('11 a 50'), findsOneWidget);
    await tocar(tester, 'Escolher');
    await tocar(tester, 'Abandonar');
    expect(find.text('Hora de esconder'), findsOneWidget);
  });

  testWidgets('cabe em 360x640', (tester) async {
    tester.view.physicalSize = const Size(360, 640) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await abrir(tester);
    await tocar(tester, '10');
    expect(tester.takeException(), isNull);
    await tocar(tester, '25');
    expect(tester.takeException(), isNull);
  });

  testWidgets('regras', (tester) async {
    await abrir(tester);
    await tester.tap(find.byTooltip('Como funciona'));
    await tester.pumpAndSettle();
    expect(find.text('Como funciona'), findsOneWidget);
    await tocar(tester, 'Fechar');
    expect(find.text('Como funciona'), findsNothing);
  });
}

import 'package:emprensadinho/ambiente.dart';
import 'package:emprensadinho/efeitos.dart';
import 'package:emprensadinho/main.dart';
import 'package:emprensadinho/preferencias.dart';
import 'package:emprensadinho/tela_acesa.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'apoio.dart';

late DateTime agora;
late List<Object?> chamadas;

Future<Ambiente> abrir(WidgetTester tester, [Map<String, Object> valores = const {}]) async {
  SharedPreferences.setMockInitialValues(valores);
  final ambiente = Ambiente(
    preferencias: await Preferencias.carregar(),
    efeitos: Efeitos.silencioso(),
    aleatorio: Fixo(24), // secreto 25
    agora: () => agora,
  );
  await tester.pumpWidget(EmprensadinhoApp(ambiente: ambiente));
  await tester.pumpAndSettle();
  return ambiente;
}

Future<void> tocar(WidgetTester tester, String texto) async {
  await tester.tap(find.text(texto));
  await tester.pumpAndSettle();
}

Future<void> tocarDica(WidgetTester tester, String tooltip) async {
  await tester.tap(find.byTooltip(tooltip));
  await tester.pumpAndSettle();
}

Future<void> jogarRodada(WidgetTester tester) async {
  await tocar(tester, '25');
  await tocar(tester, 'Nova rodada');
}

int ms(Duration d) => agora.add(d).millisecondsSinceEpoch;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final mensageiro = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  setUp(() {
    agora = DateTime(2026, 12, 7, 20);
    chamadas = [];
    mensageiro.setMockMethodCallHandler(canalTela, (chamada) async {
      chamadas.add(chamada.arguments);
      return null;
    });
  });
  tearDown(() => mensageiro.setMockMethodCallHandler(canalTela, null));

  testWidgets('intervalo depois de 3 rodadas por jogador', (tester) async {
    final ambiente = await abrir(tester);
    expect(find.text('Quantos jogadores?'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      await tocarDica(tester, 'Menos');
    }
    expect(find.text('2'), findsOneWidget);
    expect(find.text('Intervalo a cada 6 rodadas (3 por jogador).'), findsOneWidget);
    await tocar(tester, 'Começar');
    expect(find.text('Rodada 1 de 6 até o intervalo'), findsOneWidget);

    for (var i = 0; i < 6; i++) {
      await jogarRodada(tester);
    }
    expect(find.text('Intervalo'), findsOneWidget);
    expect(find.text('05:00'), findsOneWidget);
    expect(find.text('6 rodadas jogadas. Hora de respirar!'), findsOneWidget);
    expect(chamadas.last, true);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Intervalo'), findsOneWidget);

    agora = agora.add(const Duration(minutes: 5));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Fim do intervalo!'), findsOneWidget);
    expect(find.text('00:00'), findsOneWidget);
    expect(find.text('Voltar ao jogo'), findsOneWidget);

    await tocar(tester, 'Voltar ao jogo');
    expect(find.text('1 a 50'), findsOneWidget);
    expect(find.text('Rodada 1 de 6 até o intervalo'), findsOneWidget);
    expect(chamadas.last, false);
    expect(ambiente.preferencias.fimIntervalo, isNull);
  });

  testWidgets('voltar depois do fim mostra 00:00', (tester) async {
    await abrir(tester, {'fim_intervalo_ms': ms(const Duration(minutes: 2))});
    agora = agora.add(const Duration(minutes: 20));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('00:00'), findsOneWidget);
    expect(find.text('Voltar ao jogo'), findsOneWidget);
    expect(find.textContaining('-'), findsNothing);
  });

  testWidgets('app reaberto no meio do intervalo', (tester) async {
    await abrir(tester, {'fim_intervalo_ms': ms(const Duration(minutes: 2))});
    expect(find.text('Intervalo'), findsOneWidget);
    expect(find.text('02:00'), findsOneWidget);
    expect(find.text('Hora de respirar!'), findsOneWidget);
    expect(chamadas.last, true);
    await tocar(tester, 'Pular intervalo');
    expect(find.text('Quantos jogadores?'), findsOneWidget);
    expect(chamadas.last, false);
  });

  testWidgets('app reaberto com intervalo vencido', (tester) async {
    final ambiente = await abrir(tester, {'fim_intervalo_ms': ms(const Duration(minutes: -1))});
    expect(find.text('Quantos jogadores?'), findsOneWidget);
    expect(ambiente.preferencias.fimIntervalo, isNull);
  });

  testWidgets('configurações', (tester) async {
    final ambiente = await abrir(tester);
    await tocar(tester, 'Começar');
    await tocarDica(tester, 'Configurações');
    expect(find.text('Duração do intervalo'), findsOneWidget);
    expect(find.text('5 min'), findsOneWidget);
    await tocarDica(tester, 'Mais');
    expect(find.text('6 min'), findsOneWidget);
    expect(ambiente.preferencias.minutosIntervalo, 6);
  });

  testWidgets('trocar jogadores zera a contagem', (tester) async {
    await abrir(tester, {'jogadores': 2});
    await tocar(tester, 'Começar');
    await jogarRodada(tester);
    expect(find.text('Rodada 2 de 6 até o intervalo'), findsOneWidget);
    await tocarDica(tester, 'Jogadores');
    expect(find.text('Quantos jogadores?'), findsOneWidget);
    await tocar(tester, 'Começar');
    expect(find.text('Rodada 1 de 6 até o intervalo'), findsOneWidget);
  });

  testWidgets('jogadores no meio da rodada pede confirmação', (tester) async {
    await abrir(tester);
    await tocar(tester, 'Começar');
    await tocar(tester, '10');
    await tocarDica(tester, 'Jogadores');
    expect(find.text('Abandonar a rodada?'), findsOneWidget);
    await tocar(tester, 'Continuar');
    expect(find.text('11 a 50'), findsOneWidget);
  });
}

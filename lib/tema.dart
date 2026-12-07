import 'package:flutter/material.dart';

/// Paleta própria do Emprensadinho.
abstract final class Cores {
  static const fundo = Color(0xFF101418);
  static const superficie = Color(0xFF1B2128);
  static const borda = Color(0xFF2A323C);
  static const texto = Color(0xFFF2F5F7);
  static const textoApagado = Color(0xFF9AA5B1);
  static const aberta = Color(0xFF2EC4B6);
  static const textoAberta = Color(0xFF06201D);
  static const fechada = Color(0xFF161B21);
  static const textoFechada = Color(0xFF3A4450);
  static const destaque = Color(0xFFFF9F1C);
  static const textoDestaque = Color(0xFF1A1000);
  static const perdeu = Color(0xFFE71D36);
  static const textoPerdeu = Color(0xFFFFFFFF);
}

ThemeData temaEmprensadinho() {
  const botao = Size(64, 52);
  const textoBotao = TextStyle(fontSize: 17, fontWeight: FontWeight.w700);
  return ThemeData(
    colorScheme: const ColorScheme.dark(
      primary: Cores.destaque,
      onPrimary: Cores.textoDestaque,
      secondary: Cores.aberta,
      onSecondary: Cores.textoAberta,
      surface: Cores.superficie,
      onSurface: Cores.texto,
      onSurfaceVariant: Cores.textoApagado,
      outline: Cores.borda,
      error: Cores.perdeu,
      onError: Cores.textoPerdeu,
    ),
    scaffoldBackgroundColor: Cores.fundo,
    appBarTheme: const AppBarTheme(backgroundColor: Cores.fundo),
    bottomSheetTheme: const BottomSheetThemeData(backgroundColor: Cores.superficie, showDragHandle: false),
    filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(minimumSize: botao, textStyle: textoBotao)),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: botao,
        textStyle: textoBotao,
        foregroundColor: Cores.texto,
        side: const BorderSide(color: Cores.borda, width: 2),
      ),
    ),
  );
}

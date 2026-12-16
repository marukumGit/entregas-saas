import 'package:flutter/material.dart';

/// Identidade visual do app. Mesmas cores do site (web/src/styles/_tokens.scss).
class Cores {
  static const primaria = Color(0xFF1B6E5A);
  static const texto = Color(0xFF1D2327);
  static const textoSuave = Color(0xFF5F6B72);
  static const borda = Color(0xFFD9DEE3);
  static const fundo = Color(0xFFF5F7F8);
  static const sucesso = Color(0xFF1E7A3C);
  static const erro = Color(0xFFB42318);
  static const alerta = Color(0xFF8A5300);
  static const alertaFundo = Color(0xFFFFF4D6);
  static const laranja = Color(0xFFC2410C);
}

ThemeData temaApp() {
  final esquema = ColorScheme.fromSeed(
    seedColor: Cores.primaria,
    primary: Cores.primaria,
    error: Cores.erro,
    surface: Colors.white,
  );
  const raio = BorderRadius.all(Radius.circular(8));
  return ThemeData(
    colorScheme: esquema,
    useMaterial3: true,
    scaffoldBackgroundColor: Cores.fundo,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: Cores.texto,
      elevation: 0,
      scrolledUnderElevation: 1,
    ),
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: raio,
        borderSide: BorderSide(color: Cores.borda),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: raio,
        borderSide: BorderSide(color: Cores.borda),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(
          64,
          48,
        ), // alvo grande: usado em pé, na portaria
        shape: const RoundedRectangleBorder(borderRadius: raio),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 48),
        shape: const RoundedRectangleBorder(borderRadius: raio),
      ),
    ),
    cardTheme: const CardThemeData(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        side: BorderSide(color: Cores.borda),
      ),
    ),
  );
}

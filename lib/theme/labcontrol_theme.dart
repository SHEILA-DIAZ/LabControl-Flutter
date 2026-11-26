import 'package:material_ui/material_ui.dart';

const _celeste = Color(0xFF00AEEF);
const _blanco = Color(0xFFFFFFFF);
const _celesteClaro = Color(0xFFE6F7FF);
const _azulOscuro = Color(0xFF173E58);
const _grisClaro = Color(0xFFF5F7FA);

final labControlTheme = ThemeData(
  useMaterial3: true,
  scaffoldBackgroundColor: _grisClaro,
  colorScheme: ColorScheme.fromSeed(
    seedColor: _celeste,
    primary: _celeste,
    onPrimary: _azulOscuro,
    primaryContainer: _celesteClaro,
    onPrimaryContainer: _azulOscuro,
    surface: _blanco,
    surfaceContainerLow: _grisClaro,
    onSurface: _azulOscuro,
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: _celeste,
    foregroundColor: _azulOscuro,
    titleTextStyle: TextStyle(
      color: _azulOscuro,
      fontSize: 22,
      fontWeight: FontWeight.w700,
    ),
  ),
  cardTheme: CardThemeData(
    color: _blanco,
    margin: EdgeInsets.zero,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: _blanco,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: _azulOscuro, width: 2),
    ),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: const Size(48, 48),
      textStyle: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
    ),
  ),
  floatingActionButtonTheme: const FloatingActionButtonThemeData(
    backgroundColor: _celeste,
    foregroundColor: _azulOscuro,
    extendedTextStyle: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(foregroundColor: _azulOscuro),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(foregroundColor: _azulOscuro),
  ),
  progressIndicatorTheme: const ProgressIndicatorThemeData(color: _azulOscuro),
);

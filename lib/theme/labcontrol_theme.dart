import 'package:material_ui/material_ui.dart';

/// Colores compartidos de la presentación; no contienen reglas del inventario.
abstract final class LabColors {
  static const navy = Color(0xFF142F43);
  static const teal = Color(0xFF087F8C);
  static const tealSoft = Color(0xFFE2F4F2);
  static const indigo = Color(0xFF4E5DB5);
  static const indigoSoft = Color(0xFFEEF0FF);
  static const green = Color(0xFF166B4C);
  static const greenSoft = Color(0xFFE5F5EC);
  static const amber = Color(0xFF8A5310);
  static const amberSoft = Color(0xFFFFF3DB);
  static const background = Color(0xFFF3F6FA);
  static const muted = Color(0xFF586B7C);
  static const border = Color(0xFFDFE7EF);
  static const headerGradient = LinearGradient(
    colors: [Color(0xFF142F43), Color(0xFF17576A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

final labControlTheme = ThemeData(
  useMaterial3: true,
  fontFamily: 'Manrope',
  scaffoldBackgroundColor: LabColors.background,
  colorScheme: ColorScheme.fromSeed(
    seedColor: LabColors.teal,
    primary: LabColors.teal,
    onPrimary: Colors.white,
    primaryContainer: LabColors.tealSoft,
    onPrimaryContainer: LabColors.navy,
    secondary: LabColors.indigo,
    secondaryContainer: LabColors.indigoSoft,
    surface: Colors.white,
    surfaceContainerLow: LabColors.background,
    onSurface: LabColors.navy,
    onSurfaceVariant: LabColors.muted,
    outline: const Color(0xFF8093A3),
    outlineVariant: LabColors.border,
    error: const Color(0xFFB33142),
    onError: Colors.white,
  ),
  textTheme: const TextTheme(
    displaySmall: TextStyle(
      fontSize: 34,
      fontWeight: FontWeight.w800,
      letterSpacing: -1.2,
      height: 1.15,
    ),
    headlineMedium: TextStyle(
      fontSize: 28,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.8,
      height: 1.2,
    ),
    headlineSmall: TextStyle(
      fontSize: 24,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.5,
      height: 1.25,
    ),
    titleLarge: TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w700,
      height: 1.3,
    ),
    titleMedium: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w700,
      height: 1.4,
    ),
    titleSmall: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w700,
      height: 1.4,
    ),
    bodyLarge: TextStyle(fontSize: 16, height: 1.55),
    bodyMedium: TextStyle(fontSize: 14, height: 1.5),
    bodySmall: TextStyle(fontSize: 12, height: 1.5),
    labelLarge: TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w700,
      height: 1.4,
    ),
    labelMedium: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w700,
      height: 1.4,
    ),
  ).apply(bodyColor: LabColors.navy, displayColor: LabColors.navy),
  appBarTheme: const AppBarTheme(
    backgroundColor: LabColors.background,
    foregroundColor: LabColors.navy,
    elevation: 0,
    scrolledUnderElevation: 0,
    centerTitle: false,
    titleTextStyle: TextStyle(
      fontFamily: 'Manrope',
      color: LabColors.navy,
      fontSize: 20,
      fontWeight: FontWeight.w800,
    ),
  ),
  cardTheme: CardThemeData(
    color: Colors.white,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    margin: EdgeInsets.zero,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(22),
      side: const BorderSide(color: LabColors.border),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
    labelStyle: const TextStyle(color: LabColors.muted),
    prefixIconColor: LabColors.muted,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: LabColors.border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: LabColors.teal, width: 2),
    ),
    errorMaxLines: 3,
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: const Size(48, 52),
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
      textStyle: const TextStyle(
        fontFamily: 'Manrope',
        fontSize: 15,
        fontWeight: FontWeight.w700,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      minimumSize: const Size(48, 48),
      foregroundColor: LabColors.navy,
      side: const BorderSide(color: LabColors.border),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: LabColors.teal,
      minimumSize: const Size(48, 48),
    ),
  ),
  floatingActionButtonTheme: FloatingActionButtonThemeData(
    backgroundColor: LabColors.teal,
    foregroundColor: Colors.white,
    elevation: 3,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    extendedTextStyle: const TextStyle(
      fontFamily: 'Manrope',
      fontSize: 15,
      fontWeight: FontWeight.w700,
    ),
  ),
  snackBarTheme: SnackBarThemeData(
    behavior: SnackBarBehavior.floating,
    backgroundColor: LabColors.navy,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
  ),
  dividerTheme: const DividerThemeData(color: LabColors.border, thickness: 1),
  progressIndicatorTheme: const ProgressIndicatorThemeData(
    color: LabColors.teal,
  ),
);

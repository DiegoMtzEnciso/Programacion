import 'package:flutter/material.dart';

/// Tema actual de toda la app. Cualquier pantalla lo cambia con [alternarTema].
final temaApp = ValueNotifier<ThemeMode>(ThemeMode.light);

void alternarTema() => temaApp.value =
    temaApp.value == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;

const duracionTema = Duration(milliseconds: 420);
const curvaTema = Curves.easeInOutCubic;

class AppColores {
  // Claro: superficies luminosas con índigo y cian.
  static const indigo = Color(0xFF4F46E5);
  static const indigoProfundo = Color(0xFF1E1B4B);
  static const cian = Color(0xFF0891B2);
  static const fondoClaro = Color(0xFFF1F5F9);
  // Oscuro: #09090B con morado y cian.
  static const negro = Color(0xFF09090B);
  static const morado = Color(0xFF8B5CF6);
  static const cianNeon = Color(0xFF22D3EE);
}

ThemeData construirTema(Brightness brillo) {
  final oscuro = brillo == Brightness.dark;
  final esquema = ColorScheme.fromSeed(
    seedColor: oscuro ? AppColores.morado : AppColores.indigo,
    brightness: brillo,
    primary: oscuro ? AppColores.morado : AppColores.indigo,
    onPrimary: Colors.white,
    secondary: oscuro ? AppColores.cianNeon : AppColores.cian,
    onSecondary: oscuro ? AppColores.negro : Colors.white,
    surface: oscuro ? AppColores.negro : const Color(0xFFF8FAFC),
  );
  final redondeo = BorderRadius.circular(14);
  final bordeSuave = (oscuro ? Colors.white : AppColores.indigo)
      .withValues(alpha: oscuro ? 0.14 : 0.18);
  final botonGrande = const WidgetStatePropertyAll(Size.fromHeight(52));
  final formaBoton =
      WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: redondeo));

  return ThemeData(
    useMaterial3: true,
    brightness: brillo,
    colorScheme: esquema,
    scaffoldBackgroundColor: oscuro ? AppColores.negro : AppColores.fondoClaro,
    appBarTheme: AppBarTheme(
      // En claro se conserva el AppBar azul oscuro del planteamiento original.
      backgroundColor: oscuro ? AppColores.negro : AppColores.indigoProfundo,
      foregroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: const TextStyle(
          fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: oscuro
          ? Colors.white.withValues(alpha: 0.05)
          : Colors.white.withValues(alpha: 0.85),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
          borderRadius: redondeo, borderSide: BorderSide(color: bordeSuave)),
      enabledBorder: OutlineInputBorder(
          borderRadius: redondeo, borderSide: BorderSide(color: bordeSuave)),
      focusedBorder: OutlineInputBorder(
          borderRadius: redondeo,
          borderSide: BorderSide(color: esquema.primary, width: 2)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        minimumSize: botonGrande,
        shape: formaBoton,
        textStyle: const WidgetStatePropertyAll(
            TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        minimumSize: botonGrande,
        shape: formaBoton,
        side: WidgetStatePropertyAll(BorderSide(color: bordeSuave)),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: esquema.secondary,
      foregroundColor: esquema.onSecondary,
    ),
    chipTheme: ChipThemeData(
      shape: const StadiumBorder(),
      side: BorderSide(color: bordeSuave),
      backgroundColor: oscuro
          ? Colors.white.withValues(alpha: 0.04)
          : Colors.white.withValues(alpha: 0.7),
      selectedColor: esquema.primary.withValues(alpha: oscuro ? 0.35 : 0.15),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: redondeo),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: oscuro ? const Color(0xFF18181B) : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
  );
}

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'screens/login_screen.dart';

void main() {
  // En Chrome, SQLite corre en WebAssembly y se guarda en IndexedDB.
  if (kIsWeb) databaseFactory = databaseFactoryFfiWebNoWebWorker;
  runApp(const BibliotecaApp());
}

class BibliotecaApp extends StatelessWidget {
  const BibliotecaApp({super.key});

  static const azulMarino = Color(0xFF1E2A5A);
  static const teal = Color(0xFF0F8B7D);
  static const fondo = Color(0xFFF5F7FB);

  @override
  Widget build(BuildContext context) {
    final esquema = ColorScheme.fromSeed(
      seedColor: azulMarino,
      primary: azulMarino,
      secondary: teal,
    );
    final redondeo = BorderRadius.circular(14);
    final botonGrande = WidgetStatePropertyAll(const Size.fromHeight(52));
    final formaBoton = WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: redondeo));

    return MaterialApp(
      title: 'Biblioteca UdeC',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: esquema,
        scaffoldBackgroundColor: fondo,
        appBarTheme: const AppBarTheme(
          backgroundColor: azulMarino,
          foregroundColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 0,
          titleTextStyle: TextStyle(
              fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white),
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: esquema.outlineVariant),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          border: OutlineInputBorder(
              borderRadius: redondeo,
              borderSide: BorderSide(color: esquema.outlineVariant)),
          enabledBorder: OutlineInputBorder(
              borderRadius: redondeo,
              borderSide: BorderSide(color: esquema.outlineVariant)),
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
          style: ButtonStyle(minimumSize: botonGrande, shape: formaBoton),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: teal,
          foregroundColor: Colors.white,
        ),
        chipTheme: ChipThemeData(
          shape: const StadiumBorder(),
          side: BorderSide(color: esquema.outlineVariant),
          backgroundColor: Colors.white,
          selectedColor: esquema.secondaryContainer,
        ),
        snackBarTheme: SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: redondeo),
        ),
        dialogTheme: DialogThemeData(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
      ),
      home: const LoginScreen(),
    );
  }
}

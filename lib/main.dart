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

  static const azulOscuro = Color(0xFF0D47A1);

  @override
  Widget build(BuildContext context) {
    final botonGrande = const Size.fromHeight(52);
    return MaterialApp(
      title: 'Pequeña APP Biblioteca',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: azulOscuro,
        appBarTheme: const AppBarTheme(
            backgroundColor: azulOscuro, foregroundColor: Colors.white),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
              minimumSize: botonGrande, textStyle: const TextStyle(fontSize: 18)),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(minimumSize: botonGrande),
        ),
      ),
      home: const LoginScreen(),
    );
  }
}

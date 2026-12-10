import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'screens/login_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/glass.dart';

void main() {
  // En Chrome, SQLite corre en WebAssembly y se guarda en IndexedDB.
  if (kIsWeb) databaseFactory = databaseFactoryFfiWebNoWebWorker;
  runApp(const BibliotecaApp());
}

class BibliotecaApp extends StatelessWidget {
  const BibliotecaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: temaApp,
      builder: (context, modo, _) => MaterialApp(
        title: 'Biblioteca UdeC',
        debugShowCheckedModeBanner: false,
        theme: construirTema(Brightness.light),
        darkTheme: construirTema(Brightness.dark),
        themeMode: modo,
        // MaterialApp mezcla los colores; GlassThemeTransition pone el vidrio encima.
        themeAnimationDuration: duracionTema,
        themeAnimationCurve: curvaTema,
        scrollBehavior: const _SinEstiramiento(),
        builder: (context, child) => GlassThemeTransition(child: child!),
        home: const LoginScreen(),
      ),
    );
  }
}

/// Quita el estiramiento y el brillo de overscroll en todas las listas.
class _SinEstiramiento extends MaterialScrollBehavior {
  const _SinEstiramiento();

  @override
  Widget buildOverscrollIndicator(
          BuildContext context, Widget child, ScrollableDetails details) =>
      child;
}

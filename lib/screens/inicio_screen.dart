import 'package:flutter/material.dart';

import '../services/database_helper.dart';
import '../theme/app_theme.dart';
import '../widgets/glass.dart';
import 'libro_form_screen.dart';
import 'libros_screen.dart';
import '../models/usuario.dart';
import 'login_screen.dart';
import 'perfil_screen.dart';

/// Pantalla de inicio: presenta el proyecto y da acceso a sus funciones.
class InicioScreen extends StatefulWidget {
  const InicioScreen({super.key});

  @override
  State<InicioScreen> createState() => _InicioScreenState();
}

class _InicioScreenState extends State<InicioScreen> {
  int? _total;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _contar();
  }

  Future<void> _contar() async {
    try {
      final total = await DatabaseHelper.instance.contarLibros();
      if (mounted) {
        setState(() {
          _total = total;
          _error = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _error = true);
    }
  }

  Future<void> _abrir(Widget pantalla, {String? aviso}) async {
    final guardado = await Navigator.push<bool>(
        context, MaterialPageRoute(builder: (_) => pantalla));
    if (!mounted) return;
    if (guardado == true && aviso != null) mostrarAviso(context, aviso);
    _contar();
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inicio'),
        actions: [
          IconButton(
            tooltip: 'Mi perfil',
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const PerfilScreen())),
          ),
          const ThemeToggleButton(),
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout),
            onPressed: () => cerrarSesion(context),
          ),
        ],
      ),
      body: GlassBackground(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _presentacion(tema),
                const SizedBox(height: 16),
                _resumen(tema),
                const SizedBox(height: 20),
                Text('¿Qué quieres hacer?',
                    style: tema.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: tema.colorScheme.onSurface)),
                const SizedBox(height: 10),
                _Acceso(
                  icono: Icons.collections_bookmark_rounded,
                  titulo: 'Mis libros',
                  detalle:
                      'Consulta, busca, filtra, edita y elimina los libros del inventario.',
                  alTocar: () => _abrir(const LibrosScreen()),
                ),
                const SizedBox(height: 12),
                _Acceso(
                  icono: Icons.add_circle_outline_rounded,
                  titulo: 'Agregar libro',
                  detalle:
                      'Registra un libro y autocompleta sus datos desde Open Library.',
                  alTocar: () =>
                      _abrir(const LibroFormScreen(), aviso: 'Libro agregado'),
                ),
                const SizedBox(height: 12),
                ValueListenableBuilder<Usuario?>(
                  valueListenable: sesionActual,
                  builder: (context, usuario, _) => _Acceso(
                    icono: Icons.account_circle_outlined,
                    titulo: 'Mi perfil',
                    detalle: usuario == null
                        ? 'Edita tus datos y cambia tu contraseña.'
                        : '${usuario.nombre} · ${usuario.correo}',
                    alTocar: () => _abrir(const PerfilScreen()),
                  ),
                ),
                const SizedBox(height: 12),
                ValueListenableBuilder<ThemeMode>(
                  valueListenable: temaApp,
                  builder: (context, modo, _) {
                    final oscuro = modo == ThemeMode.dark;
                    return _Acceso(
                      icono: oscuro
                          ? Icons.light_mode_rounded
                          : Icons.dark_mode_rounded,
                      titulo: oscuro ? 'Cambiar a modo claro' : 'Cambiar a modo oscuro',
                      detalle: 'Cambia el tema con una transición de vidrio.',
                      alTocar: alternarTema,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _presentacion(ThemeData tema) {
    final esquema = tema.colorScheme;
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(
                      colors: [esquema.primary, esquema.secondary]),
                ),
                child: const Icon(Icons.local_library_rounded,
                    color: Colors.white, size: 30),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Biblioteca UdeC',
                        style: tema.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: esquema.onSurface)),
                    Text('Pequeña APP · Inventario de libros',
                        style: TextStyle(color: esquema.onSurfaceVariant)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'Administra el inventario de libros de la biblioteca: regístralos, '
            'consúltalos y mantenlos al día. Los datos se guardan en el '
            'dispositivo con SQLite y puedes autocompletarlos desde Open Library.',
            style: TextStyle(color: esquema.onSurface, height: 1.4),
          ),
          Divider(height: 28, color: esquema.outlineVariant),
          const _Linea(
              icono: Icons.school_outlined,
              texto: 'Programación de aplicaciones · 5° A'),
          const _Linea(
              icono: Icons.account_balance_outlined,
              texto: 'Facultad de Telemática, Universidad de Colima'),
          const _Linea(
              icono: Icons.person_outline,
              texto: 'Diego Emiliano Martínez Enciso · 20215319'),
        ],
      ),
    );
  }

  Widget _resumen(ThemeData tema) {
    final esquema = tema.colorScheme;
    return GlassCard(
      child: Row(
        children: [
          Icon(Icons.inventory_2_outlined, color: esquema.secondary, size: 32),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Libros en el inventario',
                    style: TextStyle(color: esquema.onSurfaceVariant)),
                Text(
                  _error ? 'No se pudo leer la base de datos' : '${_total ?? '…'}',
                  style: _error
                      ? TextStyle(color: esquema.error)
                      : tema.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: esquema.onSurface),
                ),
              ],
            ),
          ),
          if (_error)
            TextButton(onPressed: _contar, child: const Text('Reintentar')),
        ],
      ),
    );
  }
}

class _Linea extends StatelessWidget {
  const _Linea({required this.icono, required this.texto});
  final IconData icono;
  final String texto;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(icono, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(child: Text(texto, style: TextStyle(color: color))),
        ],
      ),
    );
  }
}

class _Acceso extends StatelessWidget {
  const _Acceso({
    required this.icono,
    required this.titulo,
    required this.detalle,
    required this.alTocar,
  });
  final IconData icono;
  final String titulo;
  final String detalle;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final esquema = tema.colorScheme;
    return GlassCard(
      onTap: alTocar,
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: esquema.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icono, color: esquema.primary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo,
                    style: tema.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700, color: esquema.onSurface)),
                Text(detalle, style: TextStyle(color: esquema.onSurfaceVariant)),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: esquema.onSurfaceVariant),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../models/usuario.dart';
import '../services/database_helper.dart';
import '../widgets/glass.dart';
import 'login_screen.dart';

/// Mi perfil: editar nombre y correo, y cambiar la contraseña en SQLite.
class PerfilScreen extends StatefulWidget {
  const PerfilScreen({super.key});

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  final _db = DatabaseHelper.instance;

  final _formDatos = GlobalKey<FormState>();
  late final _nombre = TextEditingController(text: sesionActual.value?.nombre);
  late final _correo = TextEditingController(text: sesionActual.value?.correo);
  bool _guardandoDatos = false;

  final _formPassword = GlobalKey<FormState>();
  final _actual = TextEditingController();
  final _nueva = TextEditingController();
  final _confirmar = TextEditingController();
  bool _ocultar = true;
  bool _guardandoPassword = false;
  // "Siguiente" en el teclado salta de un campo a otro, no al botón del ojo.
  final _focoOjo = FocusNode(skipTraversal: true);

  Future<void> _guardarDatos(Usuario usuario) async {
    if (_guardandoDatos || !_formDatos.currentState!.validate()) return;
    setState(() => _guardandoDatos = true);
    try {
      sesionActual.value =
          await _db.actualizarUsuario(usuario.id, _nombre.text, _correo.text);
      if (mounted) mostrarAviso(context, 'Perfil actualizado');
    } on ErrorUsuario catch (e) {
      if (mounted) mostrarAviso(context, e.mensaje, error: true);
    } catch (_) {
      if (mounted) {
        mostrarAviso(context, 'No se pudo guardar el perfil. Inténtalo de nuevo.',
            error: true);
      }
    }
    if (mounted) setState(() => _guardandoDatos = false);
  }

  Future<void> _cambiarPassword(Usuario usuario) async {
    if (_guardandoPassword || !_formPassword.currentState!.validate()) return;
    setState(() => _guardandoPassword = true);
    try {
      await _db.cambiarPassword(usuario.id, _actual.text, _nueva.text);
      for (final c in [_actual, _nueva, _confirmar]) {
        c.clear();
      }
      _formPassword.currentState!.reset();
      if (mounted) FocusScope.of(context).unfocus();
      if (mounted) {
        mostrarAviso(context,
            'Contraseña actualizada. Úsala la próxima vez que inicies sesión.');
      }
    } on ErrorUsuario catch (e) {
      if (mounted) mostrarAviso(context, e.mensaje, error: true);
    } catch (_) {
      if (mounted) {
        mostrarAviso(
            context, 'No se pudo cambiar la contraseña. Inténtalo de nuevo.',
            error: true);
      }
    }
    if (mounted) setState(() => _guardandoPassword = false);
  }

  @override
  void dispose() {
    for (final c in [_nombre, _correo, _actual, _nueva, _confirmar]) {
      c.dispose();
    }
    _focoOjo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi perfil'),
        actions: [
          const ThemeToggleButton(),
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout),
            onPressed: () => cerrarSesion(context),
          ),
        ],
      ),
      body: GlassBackground(
        child: ValueListenableBuilder<Usuario?>(
          valueListenable: sesionActual,
          builder: (context, usuario, _) => usuario == null
              ? const Center(child: Text('No hay una sesión abierta'))
              : Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        _encabezado(usuario),
                        const SizedBox(height: 16),
                        _tarjetaDatos(usuario),
                        const SizedBox(height: 16),
                        _tarjetaPassword(usuario),
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  Widget _encabezado(Usuario usuario) {
    final tema = Theme.of(context);
    final esquema = tema.colorScheme;
    final iniciales = usuario.nombre
        .trim()
        .split(RegExp(r'\s+'))
        .take(2)
        .map((p) => p.isEmpty ? '' : p[0].toUpperCase())
        .join();
    return GlassCard(
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient:
                  LinearGradient(colors: [esquema.primary, esquema.secondary]),
            ),
            child: Text(iniciales,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(usuario.nombre,
                    style: tema.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700, color: esquema.onSurface)),
                Text(usuario.correo,
                    style: TextStyle(color: esquema.onSurfaceVariant)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tarjetaDatos(Usuario usuario) {
    return GlassCard(
      child: Form(
        key: _formDatos,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _Titulo(icono: Icons.badge_outlined, texto: 'Datos de la cuenta'),
            const SizedBox(height: 16),
            TextFormField(
              autovalidateMode: AutovalidateMode.onUserInteraction,
              controller: _nombre,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Nombre',
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'El nombre es obligatorio'
                  : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              autovalidateMode: AutovalidateMode.onUserInteraction,
              controller: _correo,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _guardarDatos(usuario),
              decoration: const InputDecoration(
                labelText: 'Correo',
                prefixIcon: Icon(Icons.email_outlined),
              ),
              validator: validarCorreo,
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: _guardandoDatos ? null : () => _guardarDatos(usuario),
              icon: _guardandoDatos
                  ? const _Cargando()
                  : const Icon(Icons.save_outlined),
              label: Text(_guardandoDatos ? 'Guardando…' : 'Guardar cambios'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tarjetaPassword(Usuario usuario) {
    final ojo = IconButton(
      focusNode: _focoOjo,
      tooltip: _ocultar ? 'Mostrar contraseñas' : 'Ocultar contraseñas',
      icon: Icon(
          _ocultar ? Icons.visibility_outlined : Icons.visibility_off_outlined),
      onPressed: () => setState(() => _ocultar = !_ocultar),
    );
    return GlassCard(
      child: Form(
        key: _formPassword,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _Titulo(icono: Icons.lock_reset_outlined, texto: 'Cambiar contraseña'),
            const SizedBox(height: 16),
            TextFormField(
              autovalidateMode: AutovalidateMode.onUserInteraction,
              controller: _actual,
              obscureText: _ocultar,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: 'Contraseña actual',
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: ojo,
              ),
              validator: (v) => (v == null || v.isEmpty)
                  ? 'Escribe tu contraseña actual'
                  : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              autovalidateMode: AutovalidateMode.onUserInteraction,
              controller: _nueva,
              obscureText: _ocultar,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: 'Nueva contraseña',
                helperText: 'Mínimo ${Usuario.minimoPassword} caracteres',
                prefixIcon: const Icon(Icons.key_outlined),
              ),
              validator: (v) {
                final error = validarPassword(v);
                if (error != null) return error;
                return v == _actual.text
                    ? 'Debe ser distinta de la actual'
                    : null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              autovalidateMode: AutovalidateMode.onUserInteraction,
              controller: _confirmar,
              obscureText: _ocultar,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _cambiarPassword(usuario),
              decoration: const InputDecoration(
                labelText: 'Confirmar nueva contraseña',
                prefixIcon: Icon(Icons.key_outlined),
              ),
              validator: (v) =>
                  v != _nueva.text ? 'Las contraseñas no coinciden' : null,
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed:
                  _guardandoPassword ? null : () => _cambiarPassword(usuario),
              icon: _guardandoPassword
                  ? const _Cargando()
                  : const Icon(Icons.published_with_changes_outlined),
              label: Text(
                  _guardandoPassword ? 'Actualizando…' : 'Actualizar contraseña'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Titulo extends StatelessWidget {
  const _Titulo({required this.icono, required this.texto});
  final IconData icono;
  final String texto;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Row(
      children: [
        Icon(icono, color: tema.colorScheme.primary),
        const SizedBox(width: 10),
        Text(texto,
            style: tema.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700, color: tema.colorScheme.onSurface)),
      ],
    );
  }
}

class _Cargando extends StatelessWidget {
  const _Cargando();

  @override
  Widget build(BuildContext context) => const SizedBox(
      width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2));
}

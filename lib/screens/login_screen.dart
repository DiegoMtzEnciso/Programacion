import 'package:flutter/material.dart';

import '../models/usuario.dart';
import '../services/database_helper.dart';
import '../widgets/glass.dart';
import 'inicio_screen.dart';

/// Cierra la sesión y deja sólo el login en la pila de navegación.
void cerrarSesion(BuildContext context) {
  sesionActual.value = null;
  Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
}

String? validarCorreo(String? v) {
  if (v == null || v.trim().isEmpty) return 'El correo es obligatorio';
  if (!Usuario.esCorreoValido(v)) return 'Formato de correo no válido';
  return null;
}

String? validarPassword(String? v) {
  if (v == null || v.isEmpty) return 'La contraseña es obligatoria';
  if (v.length < Usuario.minimoPassword) {
    return 'Mínimo ${Usuario.minimoPassword} caracteres';
  }
  return null;
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Usuario de prueba (no es una credencial real); vive en la tabla usuarios.
  static const _correoDemo = DatabaseHelper.correoDemo;
  static const _passwordDemo = DatabaseHelper.passwordDemo;

  final _formKey = GlobalKey<FormState>();
  final _correo = TextEditingController();
  final _password = TextEditingController();
  bool _ocultar = true;
  bool _entrando = false;
  String? _error;

  Future<void> _entrar() async {
    if (_entrando) return;
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;
    setState(() => _entrando = true);
    Usuario? usuario;
    String? error;
    try {
      usuario = await DatabaseHelper.instance
          .autenticarUsuario(_correo.text, _password.text);
      if (usuario == null) error = 'Correo o contraseña incorrectos';
    } catch (_) {
      error = 'No se pudo consultar la base de datos. Inténtalo de nuevo.';
    }
    if (!mounted) return;
    if (usuario == null) {
      setState(() {
        _entrando = false;
        _error = error;
      });
      return;
    }
    sesionActual.value = usuario;
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => const InicioScreen()));
  }

  Future<void> _crearCuenta() async {
    final correo = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _RegistroSheet(),
    );
    if (correo == null || !mounted) return;
    _correo.text = correo;
    setState(() => _error = null);
    mostrarAviso(context, 'Cuenta creada. Escribe tu contraseña para entrar.');
  }

  void _usarDemo() {
    _correo.text = _correoDemo;
    _password.text = _passwordDemo;
    setState(() => _error = null);
    _formKey.currentState!.validate();
  }

  @override
  void dispose() {
    _correo.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final esquema = tema.colorScheme;

    return Scaffold(
      body: GlassBackground(
        child: SafeArea(
          child: Column(
            children: [
              // Barra superior discreta: sólo el cambio de tema.
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: ThemeToggleButton(color: esquema.onSurface),
                ),
              ),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(
                            child: Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(colors: [
                                  esquema.primary,
                                  esquema.secondary,
                                ]),
                              ),
                              child: const Icon(Icons.local_library_rounded,
                                  size: 42, color: Colors.white),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text('Biblioteca UdeC',
                              textAlign: TextAlign.center,
                              style: tema.textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: esquema.onSurface)),
                          const SizedBox(height: 4),
                          Text('Inicia sesión para administrar tus libros',
                              textAlign: TextAlign.center,
                              style: tema.textTheme.bodyMedium
                                  ?.copyWith(color: esquema.onSurfaceVariant)),
                          const SizedBox(height: 24),
                          GlassCard(
                            padding: const EdgeInsets.all(20),
                            child: _formulario(esquema),
                          ),
                          const SizedBox(height: 16),
                          _panelDemo(tema),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _formulario(ColorScheme esquema) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            autovalidateMode: AutovalidateMode.onUserInteraction,
            controller: _correo,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Correo',
              hintText: 'usuario@ucol.mx',
              prefixIcon: Icon(Icons.email_outlined),
            ),
            validator: validarCorreo,
          ),
          const SizedBox(height: 16),
          TextFormField(
            autovalidateMode: AutovalidateMode.onUserInteraction,
            controller: _password,
            obscureText: _ocultar,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              labelText: 'Contraseña',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                tooltip: _ocultar ? 'Mostrar contraseña' : 'Ocultar contraseña',
                icon: Icon(_ocultar
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined),
                onPressed: () => setState(() => _ocultar = !_ocultar),
              ),
            ),
            validator: validarPassword,
            onFieldSubmitted: (_) => _entrar(),
          ),
          if (_error != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: esquema.errorContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.error_outline, color: esquema.onErrorContainer),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(_error!,
                        style: TextStyle(
                            color: esquema.onErrorContainer,
                            fontWeight: FontWeight.w500)),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _entrando ? null : _entrar,
            icon: _entrando
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.login),
            label: Text(_entrando ? 'Entrando…' : 'Entrar'),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: _entrando ? null : _crearCuenta,
            icon: const Icon(Icons.person_add_alt_1_outlined),
            label: const Text('Crear cuenta nueva'),
          ),
        ],
      ),
    );
  }

  Widget _panelDemo(ThemeData tema) {
    final esquema = tema.colorScheme;
    return GlassCard(
      radio: 16,
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      child: Row(
        children: [
          Icon(Icons.key_rounded, color: esquema.secondary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Usuario de prueba',
                    style: tema.textTheme.labelLarge
                        ?.copyWith(color: esquema.onSurfaceVariant)),
                SelectableText('$_correoDemo  ·  $_passwordDemo',
                    style: tema.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600, color: esquema.onSurface)),
              ],
            ),
          ),
          TextButton(onPressed: _usarDemo, child: const Text('Usar')),
        ],
      ),
    );
  }
}

/// Formulario de registro: nombre, correo y contraseña guardados en SQLite.
/// Al terminar devuelve el correo registrado.
class _RegistroSheet extends StatefulWidget {
  const _RegistroSheet();

  @override
  State<_RegistroSheet> createState() => _RegistroSheetState();
}

class _RegistroSheetState extends State<_RegistroSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _correo = TextEditingController();
  final _password = TextEditingController();
  final _confirmar = TextEditingController();
  bool _ocultar = true;
  bool _guardando = false;
  String? _error;
  // "Siguiente" en el teclado salta del campo contraseña a confirmar, no al ojo.
  final _focoOjo = FocusNode(skipTraversal: true);

  Future<void> _registrar() async {
    if (_guardando || !_formKey.currentState!.validate()) return;
    setState(() {
      _guardando = true;
      _error = null;
    });
    try {
      final u = await DatabaseHelper.instance
          .registrarUsuario(_nombre.text, _correo.text, _password.text);
      if (mounted) Navigator.pop(context, u.correo);
    } on ErrorUsuario catch (e) {
      _fallo(e.mensaje);
    } catch (_) {
      _fallo('No se pudo guardar la cuenta. Inténtalo de nuevo.');
    }
  }

  void _fallo(String mensaje) {
    if (!mounted) return;
    setState(() {
      _guardando = false;
      _error = mensaje;
    });
  }

  @override
  void dispose() {
    for (final c in [_nombre, _correo, _password, _confirmar]) {
      c.dispose();
    }
    _focoOjo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final esquema = tema.colorScheme;
    const espacio = SizedBox(height: 14);
    final ojo = IconButton(
      focusNode: _focoOjo,
      tooltip: _ocultar ? 'Mostrar contraseña' : 'Ocultar contraseña',
      icon: Icon(
          _ocultar ? Icons.visibility_outlined : Icons.visibility_off_outlined),
      onPressed: () => setState(() => _ocultar = !_ocultar),
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(
          24, 0, 24, 24 + MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Crear cuenta nueva',
                  style: tema.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700, color: esquema.onSurface)),
              Text('Tus datos se guardan en este dispositivo.',
                  style: TextStyle(color: esquema.onSurfaceVariant)),
              const SizedBox(height: 18),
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
              espacio,
              TextFormField(
                autovalidateMode: AutovalidateMode.onUserInteraction,
                controller: _correo,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Correo',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                validator: validarCorreo,
              ),
              espacio,
              TextFormField(
                autovalidateMode: AutovalidateMode.onUserInteraction,
                controller: _password,
                obscureText: _ocultar,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: 'Contraseña',
                  helperText: 'Mínimo ${Usuario.minimoPassword} caracteres',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: ojo,
                ),
                validator: validarPassword,
              ),
              espacio,
              TextFormField(
                autovalidateMode: AutovalidateMode.onUserInteraction,
                controller: _confirmar,
                obscureText: _ocultar,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _registrar(),
                decoration: const InputDecoration(
                  labelText: 'Confirmar contraseña',
                  prefixIcon: Icon(Icons.lock_reset_outlined),
                ),
                validator: (v) => v != _password.text
                    ? 'Las contraseñas no coinciden'
                    : null,
              ),
              if (_error != null) ...[
                espacio,
                Text(_error!,
                    style: TextStyle(
                        color: esquema.error, fontWeight: FontWeight.w600)),
              ],
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _guardando ? null : _registrar,
                icon: _guardando
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.how_to_reg_outlined),
                label: Text(_guardando ? 'Creando cuenta…' : 'Crear cuenta'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

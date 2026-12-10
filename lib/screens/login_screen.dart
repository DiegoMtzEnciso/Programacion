import 'package:flutter/material.dart';

import '../widgets/glass.dart';
import 'inicio_screen.dart';

/// Cierra la sesión y deja sólo el login en la pila de navegación.
void cerrarSesion(BuildContext context) => Navigator.of(context)
    .pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Usuario de prueba (no es una credencial real).
  static const _correoDemo = 'demo@ucol.mx';
  static const _passwordDemo = 'Demo1234';

  final _formKey = GlobalKey<FormState>();
  final _correo = TextEditingController();
  final _password = TextEditingController();
  bool _ocultar = true;
  String? _error;

  void _entrar() {
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;
    if (_correo.text.trim() == _correoDemo && _password.text == _passwordDemo) {
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => const InicioScreen()));
    } else {
      setState(() => _error = 'Correo o contraseña incorrectos');
    }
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
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _correo,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Correo',
              hintText: 'usuario@ucol.mx',
              prefixIcon: Icon(Icons.email_outlined),
            ),
            validator: (v) {
              if (v == null || v.trim().isEmpty) {
                return 'El correo es obligatorio';
              }
              if (!RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$').hasMatch(v.trim())) {
                return 'Formato de correo no válido';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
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
            validator: (v) {
              if (v == null || v.isEmpty) return 'La contraseña es obligatoria';
              if (v.length < 6) return 'Mínimo 6 caracteres';
              return null;
            },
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
            onPressed: _entrar,
            icon: const Icon(Icons.login),
            label: const Text('Entrar'),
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

import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// SnackBar flotante con icono: color de acento si es éxito, rojo si es error.
void mostrarAviso(BuildContext context, String mensaje, {bool error = false}) {
  final esquema = Theme.of(context).colorScheme;
  final fondo = error ? esquema.error : esquema.secondary;
  final texto = error ? esquema.onError : esquema.onSecondary;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      backgroundColor: fondo,
      content: Row(children: [
        Icon(error ? Icons.error_outline : Icons.check_circle_outline,
            color: texto),
        const SizedBox(width: 12),
        Expanded(child: Text(mensaje, style: TextStyle(color: texto))),
      ]),
    ));
}

/// Superficie de vidrio: desenfoca lo que hay detrás, relleno translúcido y
/// borde semitransparente. Si recibe [onTap] se puede tocar.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radio = 20,
    this.tinte,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radio;
  final Color? tinte;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final oscuro = Theme.of(context).brightness == Brightness.dark;
    final borde = BorderRadius.circular(radio);
    return ClipRRect(
      borderRadius: borde,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Material(
          color: tinte ??
              (oscuro
                  ? Colors.white.withValues(alpha: 0.06)
                  : Colors.white.withValues(alpha: 0.62)),
          shape: RoundedRectangleBorder(
            borderRadius: borde,
            side: BorderSide(
              color: (oscuro ? Colors.white : AppColores.indigo)
                  .withValues(alpha: oscuro ? 0.12 : 0.16),
            ),
          ),
          child: InkWell(
            onTap: onTap,
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
  }
}

/// Fondo degradado con dos manchas de color para que el vidrio tenga qué desenfocar.
class GlassBackground extends StatelessWidget {
  const GlassBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final oscuro = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: oscuro
              ? const [AppColores.negro, Color(0xFF130B26)]
              : const [Color(0xFFF8FAFC), Color(0xFFE0E7FF)],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          _Mancha(
            alineacion: const Alignment(-1.4, -1.1),
            color: esquema.primary.withValues(alpha: oscuro ? 0.35 : 0.22),
            tamano: 340,
          ),
          _Mancha(
            alineacion: const Alignment(1.5, 1.05),
            color: esquema.secondary.withValues(alpha: oscuro ? 0.22 : 0.2),
            tamano: 380,
          ),
          child,
        ],
      ),
    );
  }
}

class _Mancha extends StatelessWidget {
  const _Mancha(
      {required this.alineacion, required this.color, required this.tamano});
  final Alignment alineacion;
  final Color color;
  final double tamano;

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: Align(
          alignment: alineacion,
          child: Container(
            width: tamano,
            height: tamano,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                  colors: [color, color.withValues(alpha: 0)]),
            ),
          ),
        ),
      );
}

/// Botón de un clic para cambiar de tema; el icono entra con fade + escala + giro.
class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({super.key, this.color});
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: temaApp,
      builder: (context, modo, _) {
        final oscuro = modo == ThemeMode.dark;
        return IconButton(
          tooltip: oscuro ? 'Cambiar a modo claro' : 'Cambiar a modo oscuro',
          color: color,
          onPressed: alternarTema,
          icon: AnimatedSwitcher(
            duration: duracionTema,
            switchInCurve: curvaTema,
            switchOutCurve: curvaTema,
            transitionBuilder: (child, animacion) => FadeTransition(
              opacity: animacion,
              child: ScaleTransition(
                scale: Tween(begin: 0.6, end: 1.0).animate(animacion),
                child: RotationTransition(
                  turns: Tween(begin: -0.25, end: 0.0).animate(animacion),
                  child: child,
                ),
              ),
            ),
            child: Icon(
              oscuro ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              key: ValueKey(oscuro),
            ),
          ),
        );
      },
    );
  }
}

/// Glass crossfade: mientras MaterialApp mezcla los colores del tema viejo y
/// el nuevo, un velo de vidrio esmerilado aparece y se desvanece con una
/// escala sutil sobre toda la app. No reconstruye las pantallas, así que la
/// navegación y los formularios conservan su estado.
class GlassThemeTransition extends StatefulWidget {
  const GlassThemeTransition({super.key, required this.child});
  final Widget child;

  @override
  State<GlassThemeTransition> createState() => _GlassThemeTransitionState();
}

class _GlassThemeTransitionState extends State<GlassThemeTransition>
    with SingleTickerProviderStateMixin {
  late final _control =
      AnimationController(vsync: this, duration: duracionTema);
  late final _curva = CurvedAnimation(parent: _control, curve: curvaTema);
  // 0 -> 1 -> 0: el vidrio llega a su máximo a mitad del cambio.
  late final _opacidad = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 45),
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 55),
  ]).animate(_curva);
  late final _escala = Tween(begin: 1.03, end: 1.0).animate(_curva);

  @override
  void initState() {
    super.initState();
    temaApp.addListener(_animar);
  }

  void _animar() => _control.forward(from: 0);

  @override
  void dispose() {
    temaApp.removeListener(_animar);
    _curva.dispose();
    _control.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final velo = Theme.of(context).colorScheme.surface;
    return Stack(
      children: [
        widget.child,
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _control,
              builder: (context, _) => _control.isAnimating
                  ? FadeTransition(
                      opacity: _opacidad,
                      child: ScaleTransition(
                        scale: _escala,
                        child: ClipRect(
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                            child: ColoredBox(
                                color: velo.withValues(alpha: 0.28)),
                          ),
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        ),
      ],
    );
  }
}

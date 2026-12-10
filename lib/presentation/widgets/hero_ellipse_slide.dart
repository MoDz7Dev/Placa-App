import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Primer slide del onboarding (portada "hero").
///
/// Animaciones:
/// * El auto entra "arrancando" desde la izquierda hasta el centro.
/// * Al terminar la entrada el motor queda encendido: vibración sutil del
///   vehículo y humo saliendo por el escape.
/// * Los faros delanteros se encienden con un resplandor cálido.
/// * Logo, elipse de fondo y textos quedan alineados y proporcionados.
class HeroEllipseSlide extends StatefulWidget {
  final String logo;
  final String carImage;
  final String title;
  final String subtitle;
  final Color color;

  const HeroEllipseSlide({
    super.key,
    required this.logo,
    required this.carImage,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  @override
  State<HeroEllipseSlide> createState() => _HeroEllipseSlideState();
}

class _HeroEllipseSlideState extends State<HeroEllipseSlide>
    with TickerProviderStateMixin {
  /// Entrada del auto (arranque desde la izquierda).
  late final AnimationController _driveController;
  late final Animation<double> _driveAnimation;
  late final Animation<double> _scaleAnimation;

  /// Vibración del motor encendido.
  late final AnimationController _idleController;

  /// Humo continuo del escape.
  late final AnimationController _smokeController;

  /// Resplandor de los faros.
  late final AnimationController _lightController;

  bool _engineOn = false;

  @override
  void initState() {
    super.initState();

    _driveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
    _driveAnimation = CurvedAnimation(
      parent: _driveController,
      // easeOutBack da un pequeño "rebote" al frenar: se siente como que el
      // auto llega y se detiene después de arrancar.
      curve: Curves.easeOutBack,
    );
    _scaleAnimation = Tween<double>(begin: 0.82, end: 1.0).animate(
      CurvedAnimation(parent: _driveController, curve: Curves.easeOutCubic),
    );

    _idleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
    );
    _smokeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
    _lightController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    // El motor "arranca" al terminar la entrada: recién ahí vibra, humea y
    // se encienden los faros.
    _driveController
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _startEngine();
        }
      })
      ..forward();
  }

  void _startEngine() {
    if (!mounted || _engineOn) return;
    setState(() => _engineOn = true);
    _idleController.repeat(reverse: true);
    _smokeController.repeat();
    _lightController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _driveController.dispose();
    _idleController.dispose();
    _smokeController.dispose();
    _lightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Zona superior: elipse de color + logo + auto animado.
        Expanded(
          flex: 58,
          child: LayoutBuilder(
            builder: (context, constraints) => _buildCarStage(constraints),
          ),
        ),
        // Zona inferior: títulos alineados con el escenario superior.
        Expanded(flex: 42, child: _buildTexts()),
      ],
    );
  }

  /// Escenario superior: fondo curvo, logo y el auto con sus animaciones
  /// (entrada, motor encendido, humo del escape y faros).
  Widget _buildCarStage(BoxConstraints constraints) {
    final double stageHeight = constraints.maxHeight;
    final double carWidth = math.min(constraints.maxWidth * 0.74, 290.0);
    final double carHeight = carWidth * 0.58;
    // El auto (Jimny) mira hacia la izquierda: entra desde la derecha, como
    // si avanzara de frente hacia el centro de la pantalla.
    final double driveStart = constraints.maxWidth * 0.95;

    return Stack(
      alignment: Alignment.topCenter,
      children: [
        // Fondo: elipse/curva de color con degradado suave.
        Positioned.fill(
          child: CustomPaint(
            painter: _HeroBackdropPainter(color: widget.color),
          ),
        ),
        // Logo dentro de una "píldora" para que no quede flotando suelto.
        Positioned(
          top: math.max(18.0, stageHeight * 0.09),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
            ),
            child: Image.asset(widget.logo, height: 30, fit: BoxFit.contain),
          ),
        ),
        // Auto animado.
        Positioned(
          top: stageHeight * 0.33,
          child: AnimatedBuilder(
            animation: Listenable.merge([
              _driveController,
              _idleController,
              _smokeController,
              _lightController,
            ]),
            builder: (context, _) {
              // 1 -> el auto está en el centro; 0 -> está fuera de pantalla.
              final double driveT = _driveAnimation.value;
              final double dx = driveStart * (1 - driveT);
              // Vibración del motor: rango -1..1 mientras está encendido.
              final double idle = _engineOn
                  ? (_idleController.value - 0.5) * 2.6
                  : 0.0;

              return Transform.translate(
                offset: Offset(dx, idle),
                child: Transform.scale(
                  scale: _scaleAnimation.value,
                  child: SizedBox(
                    width: carWidth,
                    height: carHeight,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        // Sombra proyectada en el "piso".
                        Positioned(
                          left: carWidth * 0.14,
                          right: carWidth * 0.14,
                          bottom: 0,
                          child: Container(
                            height: 14,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.35),
                                  blurRadius: 16,
                                  spreadRadius: 3,
                                ),
                              ],
                            ),
                          ),
                        ),
                        // Humo del escape: en la imagen el escape está en la
                        // parte trasera (lado derecho del auto).
                        if (_engineOn)
                          Positioned(
                            right: -carWidth * 0.10,
                            bottom: carHeight * 0.14,
                            child: CustomPaint(
                              size: Size(carWidth * 0.5, carHeight * 0.55),
                              painter: _ExhaustSmokePainter(
                                progress: _smokeController.value,
                              ),
                            ),
                          ),
                        // Imagen del auto (la misma del primer slide).
                        Positioned.fill(
                          child: Image.asset(
                            widget.carImage,
                            fit: BoxFit.contain,
                          ),
                        ),
                        // Faro delantero encendido (el frente del auto está a
                        // la izquierda de la imagen).
                        if (_engineOn)
                          Positioned(
                            left: carWidth * 0.13,
                            bottom: carHeight * 0.50,
                            child: _HeadlightGlow(
                              intensity: _lightController.value,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  /// Textos del slide, alineados con el escenario superior.
  Widget _buildTexts() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 6),
          // Distintivo de bienvenida con "motor encendido".
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Color(0xFF48BB78),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                const Text(
                  'BIENVENIDO A PLACAPP',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.1,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            widget.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 27,
              fontWeight: FontWeight.bold,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 10),
          Flexible(
            child: Text(
              widget.subtitle,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 15,
                fontWeight: FontWeight.w300,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Fondo del escenario: elipse/curva de color con degradado suave, para que
/// el logo y el auto no queden "pegados" a un borde recto.
class _HeroBackdropPainter extends CustomPainter {
  final Color color;

  _HeroBackdropPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [color, color.withValues(alpha: 0.82)],
    ).createShader(rect);

    // Curva inferior del "escenario".
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height * 0.72)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height * 1.02,
        0,
        size.height * 0.72,
      )
      ..close();

    canvas.drawPath(path, Paint()..shader = shader);

    // Línea decorativa siguiendo la curva.
    final outline = Path()
      ..moveTo(0, size.height * 0.72)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height * 1.02,
        size.width,
        size.height * 0.72,
      );

    canvas.drawPath(
      outline,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.14)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant _HeroBackdropPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Faro delantero encendido: resplandor cálido que "respira" con [intensity].
class _HeadlightGlow extends StatelessWidget {
  final double intensity;

  const _HeadlightGlow({required this.intensity});

  @override
  Widget build(BuildContext context) {
    final double opacity = (0.45 + intensity * 0.45).clamp(0.0, 1.0);
    return Container(
      width: 30,
      height: 18,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFFF3B0).withValues(alpha: opacity),
            blurRadius: 22,
            spreadRadius: 10,
          ),
          BoxShadow(
            color: Colors.white.withValues(alpha: opacity * 0.7),
            blurRadius: 10,
            spreadRadius: 3,
          ),
        ],
      ),
    );
  }
}

/// Humo del tubo de escape: partículas que crecen y se disipan al alejarse.
class _ExhaustSmokePainter extends CustomPainter {
  final double progress;

  _ExhaustSmokePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    const int particleCount = 6;

    for (int i = 0; i < particleCount; i++) {
      // Cada partícula va desfasada para que el humo salga de forma continua.
      final double t = (progress + i / particleCount) % 1.0;

      // Sale del escape (parte baja del lado derecho) y se aleja hacia la
      // derecha y hacia arriba, disipándose.
      final double dx = size.width * (0.30 + t * 0.95);
      final double dy =
          size.height * (0.80 - t * 0.55) +
          math.sin(t * math.pi * 2) * (size.height * 0.06);

      final double radius = size.width * (0.05 + t * 0.16);
      final double alpha = (0.45 * (1 - t)).clamp(0.0, 1.0);

      canvas.drawCircle(
        Offset(dx, dy),
        radius,
        Paint()
          ..color = const Color(0xFFE6ECF3).withValues(alpha: alpha)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ExhaustSmokePainter oldDelegate) =>
      oldDelegate.progress != progress;
}

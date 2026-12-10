import 'package:flutter/material.dart';

/// Portada del primer slide:
/// una elipse de color en la parte superior con el logo y el auto
/// superpuestos, y debajo el título + subtítulo (texto blanco).
/// Ocupa toda la pantalla (sin card).
class HeroEllipseSlide extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // --- Zona superior: elipse + logo + auto (superpuestos) ---
        Expanded(
          flex: 6,
          child: Stack(
            alignment: Alignment.topCenter,
            children: [
              // La elipse de color de fondo (bajada para que no pegue arriba).
              Positioned.fill(
                child: CustomPaint(
                  painter: _EllipsePainter(color: color),
                ),
              ),
              // El auto grande, superpuesto sobre la elipse.
              // top aumentado -> el auto baja.
              Positioned(
                top: 90,
                child: Image.asset(
                  carImage,
                  fit: BoxFit.contain,
                  height: 260,
                ),
              ),
              // El logo centrado arriba.
              Positioned(
                top: 55,
                child: Image.asset(
                  logo,
                  fit: BoxFit.contain,
                  height: 46,
                ),
              ),
            ],
          ),
        ),
        // --- Zona inferior: título + subtítulo ---
        Expanded(
          flex: 4,
          child: Padding(
            padding: const EdgeInsets.only(top: 24, left: 35, right: 35),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 15,
                    fontWeight: FontWeight.w300,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Pinta una forma de elipse/curva en la parte superior.
class _EllipsePainter extends CustomPainter {
  final Color color;

  _EllipsePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    // Elipse ancha desplazada hacia abajo respecto a la versión anterior,
    // de modo que la curva quede más baja.
    final rect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height * 0.05),
      width: size.width * 1.35,
      height: size.height * 1.15,
    );
    final paint = Paint()..color = color;
    canvas.drawOval(rect, paint);
  }

  @override
  bool shouldRepaint(covariant _EllipsePainter oldDelegate) =>
      oldDelegate.color != color;
}

import 'package:flutter/material.dart';
import 'package:placa_app/config/theme/app_theme.dart';

/// Tercer slide del onboarding: animación de **escaneo de placa**.
///
/// El ciclo se repite continuamente:
/// 1. Un visor con marco de esquinas y una línea láser recorren la placa.
/// 2. Estado "Verificando placa...".
/// 3. Al encontrar los datos aparece un check animado junto al mensaje
///    "¡Datos del vehículo encontrados!".
class PlateScanSlide extends StatefulWidget {
  final String title;
  final String subtitle;
  final Color color;

  /// Placa que se muestra dentro del visor.
  final String plate;

  const PlateScanSlide({
    super.key,
    required this.title,
    required this.subtitle,
    required this.color,
    this.plate = '1234-ABC',
  });

  @override
  State<PlateScanSlide> createState() => _PlateScanSlideState();
}

class _PlateScanSlideState extends State<PlateScanSlide>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  /// Fases dentro del ciclo (0.0 -> 1.0).
  static const double _scanEnd = 0.55; // fin del barrido del láser
  static const double _foundStart = 0.72; // aparece el check de "encontrado"

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 30, left: 35, right: 35),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                widget.subtitle,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                  fontWeight: FontWeight.w300,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(left: 35, right: 35, bottom: 10),
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) => _buildScanner(_controller.value),
            ),
          ),
        ),
      ],
    );
  }

  /// Construye el visor de escaneo para un instante [t] del ciclo.
  Widget _buildScanner(double t) {
    // 0 -> 1 mientras el láser recorre la placa de arriba hacia abajo.
    final double scanProgress = (t / _scanEnd).clamp(0.0, 1.0);
    final bool found = t >= _foundStart;
    final double foundProgress = found
        ? ((t - _foundStart) / (1 - _foundStart)).clamp(0.0, 1.0)
        : 0.0;
    final bool verifying = !found && t >= _scanEnd;

    return Column(
      children: [
        // --- Visor con la placa ---
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final double visorHeight = constraints.maxHeight;
              final double beamY = scanProgress * visorHeight;

              return Stack(
                children: [
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(22),
                      child: Stack(
                        children: [
                          // Fondo tipo "pantalla de escáner".
                          Positioned.fill(
                            child: CustomPaint(
                              painter: _ScanBackdropPainter(found: found),
                            ),
                          ),
                          // Zona que el láser ya recorrió.
                          if (!found)
                            Positioned(
                              left: 0,
                              right: 0,
                              top: 0,
                              height: beamY,
                              child: Container(
                                color: widget.color.withValues(alpha: 0.20),
                              ),
                            ),
                          // Placa centrada.
                          Center(child: _buildPlate(found)),
                        ],
                      ),
                    ),
                  ),
                  // Línea láser.
                  if (!found)
                    Positioned(
                      left: 14,
                      right: 14,
                      top: (beamY - 2).clamp(0.0, visorHeight),
                      child: _LaserLine(color: widget.color),
                    ),
                  // Esquinas del visor (verdes cuando se encontró la placa).
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: _ViewfinderPainter(
                          color: found ? const Color(0xFF48BB78) : widget.color,
                        ),
                      ),
                    ),
                  ),
                  // Check animado al encontrar los datos.
                  if (found)
                    Positioned(
                      right: 16,
                      bottom: 16,
                      child: Transform.scale(
                        scale: Curves.elasticOut.transform(foundProgress),
                        child: const _FoundBadge(),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 18),
        // --- Estado del escaneo ---
        _ScanStatus(found: found, verifying: verifying, color: widget.color),
      ],
    );
  }

  /// Placa (matrícula) estilo Perú que se muestra dentro del visor.
  Widget _buildPlate(bool found) {
    return Container(
      width: 232,
      height: 100,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F8FA),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF20293A), width: 2.4),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'PERÚ',
            style: TextStyle(
              color: Color(0xFF20293A),
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              widget.plate,
              style: TextStyle(
                color: found
                    ? const Color(0xFF1B7A46)
                    : const Color(0xFF20293A),
                fontSize: 34,
                fontWeight: FontWeight.w800,
                letterSpacing: 6,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Línea láser del escáner (con halo brillante).
class _LaserLine extends StatelessWidget {
  final Color color;

  const _LaserLine({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 3,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withValues(alpha: 0.0),
            color,
            Colors.white,
            color,
            color.withValues(alpha: 0.0),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.65),
            blurRadius: 12,
            spreadRadius: 2,
          ),
        ],
      ),
    );
  }
}

/// Insignia verde con check que aparece cuando se encuentran los datos.
class _FoundBadge extends StatelessWidget {
  const _FoundBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: const Color(0xFF48BB78),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF48BB78).withValues(alpha: 0.45),
            blurRadius: 16,
            spreadRadius: 2,
          ),
        ],
      ),
      child: const Icon(Icons.check_rounded, color: Colors.white, size: 26),
    );
  }
}

/// Píldora inferior con el estado del escaneo.
class _ScanStatus extends StatelessWidget {
  final bool found;
  final bool verifying;
  final Color color;

  const _ScanStatus({
    required this.found,
    required this.verifying,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final Color accent = found ? const Color(0xFF48BB78) : color;
    final String label = found
        ? '¡Datos del vehículo encontrados!'
        : verifying
        ? 'Verificando placa...'
        : 'Escaneando placa...';

    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withValues(alpha: 0.45)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 20,
            height: 20,
            child: found
                ? const Icon(
                    Icons.verified_rounded,
                    color: Color(0xFF48BB78),
                    size: 20,
                  )
                : verifying
                ? CircularProgressIndicator(
                    strokeWidth: 2.2,
                    valueColor: AlwaysStoppedAnimation<Color>(accent),
                  )
                : Icon(Icons.qr_code_scanner_rounded, color: accent, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: Text(
                label,
                key: ValueKey<String>(label),
                style: TextStyle(
                  color: found ? const Color(0xFF9AE6B4) : Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Fondo del visor: degradado azul oscuro con una rejilla técnica sutil.
class _ScanBackdropPainter extends CustomPainter {
  final bool found;

  _ScanBackdropPainter({required this.found});

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;

    // Degradado base.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: found
              ? [const Color(0xFF17352A), const Color(0xFF10241D)]
              : [kSecondaryBlue, const Color(0xFF151F33)],
        ).createShader(rect),
    );

    // Rejilla.
    final Paint grid = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..strokeWidth = 1;

    const double step = 26;
    for (double x = step; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (double y = step; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
  }

  @override
  bool shouldRepaint(covariant _ScanBackdropPainter oldDelegate) =>
      oldDelegate.found != found;
}

/// Esquinas del visor tipo "cámara" (cuatro ángulos redondeados).
class _ViewfinderPainter extends CustomPainter {
  final Color color;

  _ViewfinderPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    const double len = 26;
    const double inset = 10;

    final double w = size.width;
    final double h = size.height;

    // Superior izquierda.
    canvas.drawPath(
      Path()
        ..moveTo(inset, inset + len)
        ..lineTo(inset, inset + 8)
        ..arcToPoint(Offset(inset + 8, inset), radius: const Radius.circular(8))
        ..lineTo(inset + len, inset),
      paint,
    );

    // Superior derecha.
    canvas.drawPath(
      Path()
        ..moveTo(w - inset - len, inset)
        ..lineTo(w - inset - 8, inset)
        ..arcToPoint(
          Offset(w - inset, inset + 8),
          radius: const Radius.circular(8),
        )
        ..lineTo(w - inset, inset + len),
      paint,
    );

    // Inferior izquierda.
    canvas.drawPath(
      Path()
        ..moveTo(inset, h - inset - len)
        ..lineTo(inset, h - inset - 8)
        ..arcToPoint(
          Offset(inset + 8, h - inset),
          radius: const Radius.circular(8),
        )
        ..lineTo(inset + len, h - inset),
      paint,
    );

    // Inferior derecha.
    canvas.drawPath(
      Path()
        ..moveTo(w - inset - len, h - inset)
        ..lineTo(w - inset - 8, h - inset)
        ..arcToPoint(
          Offset(w - inset, h - inset - 8),
          radius: const Radius.circular(8),
        )
        ..lineTo(w - inset, h - inset - len),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _ViewfinderPainter oldDelegate) =>
      oldDelegate.color != color;
}

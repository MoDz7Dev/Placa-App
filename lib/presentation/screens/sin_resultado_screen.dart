import 'package:flutter/material.dart';
import 'package:placa_app/config/theme/app_theme.dart';
import '../widgets/custom_action_button.dart';

/// Pantalla que se muestra cuando se leyó/escribió una placa pero no existe
/// en la base de prueba.
class SinResultadoScreen extends StatelessWidget {
  final String placa;
  final Color baseColor;

  const SinResultadoScreen({
    super.key,
    required this.placa,
    required this.baseColor,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kDarkBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.search_off, size: 90, color: baseColor),
              const SizedBox(height: 20),
              const Text(
                'No se encontró información',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Placa detectada',
                style: TextStyle(color: Colors.white60, fontSize: 15),
              ),
              const SizedBox(height: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                decoration: BoxDecoration(
                  color: baseColor.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: baseColor.withValues(alpha: 0.6)),
                ),
                child: Text(
                  placa,
                  style: TextStyle(
                    color: baseColor,
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 3,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Esta placa no figura en la base de prueba (datos simulados).',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white54, fontSize: 14),
              ),
              const SizedBox(height: 32),
              CustomActionButton(
                color: baseColor,
                text: 'Volver a intentar',
                icon: Icons.refresh,
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

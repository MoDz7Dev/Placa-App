import 'package:placa_app/data/models/consulta_vehiculo.dart';

/// `true` si el vehículo es una motocicleta.
bool esMotocicleta(Vehiculo v) => v.tipo.toLowerCase().contains('moto');

/// Ruta del PNG del auto para mostrar (o `null` si no hay una adecuada).
///
/// Usa la imagen del registro (`vehiculo.imagen`) y, si no la tiene, elige
/// un asset de `assets/images/` según el color/tipo del vehículo.
String? imagenVehiculo(Vehiculo v) {
  if (v.imagen != null) return v.imagen;
  if (esMotocicleta(v)) return null;

  final String color = v.color.toLowerCase();
  if (color.contains('verde')) return 'assets/images/auto_verde.png';
  if (color.contains('azul') || color.contains('negro')) {
    return 'assets/images/auto_suzuki.png';
  }
  return 'assets/images/auto_blanco.png';
}

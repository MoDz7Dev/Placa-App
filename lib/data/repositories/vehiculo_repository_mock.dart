import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:placa_app/data/models/consulta_vehiculo.dart';
import 'package:placa_app/data/repositories/vehiculo_repository.dart';

/// Implementación de [VehiculoRepository] que carga los datos de prueba
/// desde `assets/data/vehiculos.json` (en vez de tenerlos hardcodeados).
///
/// Así se pueden editar los datos sin recompilar, y es el mismo modelo que
/// consumiría una API real (solo cambia el origen de los datos).
class VehiculoRepositoryMock implements VehiculoRepository {
  static const String _assetPath = 'assets/data/vehiculos.json';

  /// Caché: el JSON se lee una sola vez.
  static Future<List<ConsultaVehiculo>>? _cache;

  Future<List<ConsultaVehiculo>> _cargar() => _cache ??= _leerAsset();

  Future<List<ConsultaVehiculo>> _leerAsset() async {
    final raw = await rootBundle.loadString(_assetPath);
    final data = jsonDecode(raw) as Map<String, dynamic>;
    return (data['vehiculos'] as List<dynamic>)
        .map((e) => ConsultaVehiculo.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<ConsultaVehiculo?> consultarPorPlaca(String criterio) async {
    // Simula la latencia de una consulta de red.
    await Future.delayed(const Duration(milliseconds: 900));

    final consulta = criterio.trim().toUpperCase();
    if (consulta.isEmpty) return null;

    final baseDatos = await _cargar();
    for (final item in baseDatos) {
      final v = item.vehiculo;
      if (v.placa.toUpperCase() == consulta ||
          (v.poliza?.toUpperCase() == consulta) ||
          (v.placaAnterior?.toUpperCase() == consulta) ||
          (v.copo?.toUpperCase() == consulta)) {
        return item;
      }
    }
    return null;
  }
}

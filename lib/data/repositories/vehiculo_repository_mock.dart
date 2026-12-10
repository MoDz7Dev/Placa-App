import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:placa_app/data/models/consulta_vehiculo.dart';
import 'package:placa_app/data/repositories/vehiculo_repository.dart';
import 'package:placa_app/data/services/registros_store.dart';

/// Implementación de [VehiculoRepository] que carga los datos de prueba
/// desde `assets/data/vehiculos.json` (en vez de tenerlos hardcodeados).
///
/// Así se pueden editar los datos sin recompilar, y es el mismo modelo que
/// consumiría una API real (solo cambia el origen de los datos).
class VehiculoRepositoryMock implements VehiculoRepository {
  static const String _assetPath = 'assets/data/vehiculos.json';

  /// Caché: los datos se leen una sola vez.
  static Future<List<ConsultaVehiculo>>? _cache;

  final RegistrosStore _store = RegistrosStore();

  Future<List<ConsultaVehiculo>> _cargar() => _cache ??= _leerTodo();

  /// Mezcla los datos de demo con los registrados localmente.
  Future<List<ConsultaVehiculo>> _leerTodo() async {
    final seed = await _leerAsset();
    final registrados = await _store.cargar();
    final resultado = <ConsultaVehiculo>[...seed];
    for (final r in registrados) {
      resultado.removeWhere((e) =>
          e.vehiculo.placa.toUpperCase() == r.vehiculo.placa.toUpperCase());
      resultado.add(r);
    }
    return resultado;
  }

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

    final consulta = _normalizar(criterio);
    if (consulta.isEmpty) return null;

    final baseDatos = await _cargar();
    for (final item in baseDatos) {
      final v = item.vehiculo;
      // Se busca por placa, póliza, placa anterior o copo. Se normaliza para
      // aceptar valores escritos como "ABC-123", "abc 123", etc.
      final candidatos = <String?>[v.placa, v.poliza, v.placaAnterior, v.copo];
      if (candidatos.any((c) => c != null && _normalizar(c) == consulta)) {
        return item;
      }
    }
    return null;
  }

  /// Deja el criterio comparable: sin espacios ni guiones y en mayúsculas.
  static String _normalizar(String valor) =>
      valor.toUpperCase().replaceAll(RegExp(r'[\s\-]'), '');

  @override
  Future<bool> registrarVehiculo(ConsultaVehiculo registro) async {
    await _store.agregar(registro);
    // Simula la latencia de "subir" a la base de datos.
    await Future.delayed(const Duration(milliseconds: 600));
    _cache = null; // fuerza recarga para que esté disponible en las búsquedas
    return true;
  }
}

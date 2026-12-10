import 'dart:convert';

import 'package:placa_app/data/models/consulta_vehiculo.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Historial local de los vehículos consultados.
///
/// Guarda las últimas [maximo] consultas en SharedPreferences (la más
/// reciente primero, sin duplicar placas) para mostrarlas en una
/// cuadrícula con su imagen y poder volver a abrir la ficha.
class HistorialStore {
  static const String _key = 'historial_consultas';

  /// Cuántas consultas se conservan en el historial.
  static const int maximo = 24;

  /// Consultas guardadas (de la más reciente a la más antigua).
  Future<List<ConsultaVehiculo>> cargar() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return const [];
    final lista = jsonDecode(raw) as List<dynamic>;
    return lista
        .map((e) => ConsultaVehiculo.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Agrega una consulta al inicio del historial (sin duplicar la placa) y
  /// devuelve la lista resultante.
  Future<List<ConsultaVehiculo>> agregar(ConsultaVehiculo consulta) async {
    final lista = [...await cargar()];
    lista.removeWhere((e) => _mismaPlaca(e, consulta));
    lista.insert(0, consulta);
    final recortada = lista.take(maximo).toList();
    await guardar(recortada);
    return recortada;
  }

  /// Reemplaza el historial completo.
  Future<void> guardar(List<ConsultaVehiculo> lista) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(lista.map((vehiculo) => vehiculo.toJson()).toList());
    await prefs.setString(_key, raw);
  }

  /// Borra todo el historial.
  Future<void> limpiar() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }

  static bool _mismaPlaca(ConsultaVehiculo a, ConsultaVehiculo b) =>
      a.vehiculo.placa.toUpperCase() == b.vehiculo.placa.toUpperCase();
}

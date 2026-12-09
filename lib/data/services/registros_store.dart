import 'dart:convert';

import 'package:placa_app/data/models/consulta_vehiculo.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persistencia local de los vehículos registrados por el usuario.
///
/// Hoy es la "base de datos" local: guarda en SharedPreferences y el
/// repositorio los mezcla con los datos de demo. Si algún día existe una API
/// real, este almacenamiento se reemplaza por un POST y esta clase desaparece.
class RegistrosStore {
  static const String _key = 'vehiculos_registrados';

  Future<List<ConsultaVehiculo>> cargar() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return const [];
    final lista = jsonDecode(raw) as List<dynamic>;
    return lista
        .map((e) => ConsultaVehiculo.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> guardar(List<ConsultaVehiculo> registros) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(registros.map((e) => e.toJson()).toList());
    await prefs.setString(_key, raw);
  }

  /// Agrega un registro (reemplaza si ya existe la misma placa).
  Future<void> agregar(ConsultaVehiculo registro) async {
    final lista = [...await cargar()];
    lista.removeWhere((e) =>
        e.vehiculo.placa.toUpperCase() ==
        registro.vehiculo.placa.toUpperCase());
    lista.add(registro);
    await guardar(lista);
  }
}
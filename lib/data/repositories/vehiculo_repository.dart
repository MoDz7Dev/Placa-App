import 'package:placa_app/data/models/consulta_vehiculo.dart';

/// Contrato para consultar un vehículo a partir de un criterio (placa,
/// póliza, placa anterior o copo).
///
/// La implementación actual es un mock local ([VehiculoRepositoryMock]).
/// El día que exista un backend/autorización oficial, se crea otra
/// implementación de esta misma interfaz y la UI no se toca.
abstract class VehiculoRepository {
  /// Devuelve el resultado de la consulta, o `null` si no hay coincidencias.
  Future<ConsultaVehiculo?> consultarPorPlaca(String criterio);

  /// Guarda un vehículo/conductor registrado (simula subirlo a la BD).
  Future<bool> registrarVehiculo(ConsultaVehiculo registro);
}

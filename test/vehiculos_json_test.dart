import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:placa_app/data/models/consulta_vehiculo.dart';

void main() {
  test('assets/data/vehiculos.json se parsea correctamente', () async {
    final raw = await File('assets/data/vehiculos.json').readAsString();
    final data = jsonDecode(raw) as Map<String, dynamic>;
    final lista = (data['vehiculos'] as List<dynamic>)
        .map((e) => ConsultaVehiculo.fromJson(e as Map<String, dynamic>))
        .toList();

    expect(lista.length, 14);
    expect(lista.any((c) => c.vehiculo.placa == 'LMN246'), isTrue);
    expect(lista.any((c) => c.vehiculo.placa == 'ABC124'), isTrue);
    // Vehículos nuevos de la BD ampliada.
    expect(lista.any((c) => c.vehiculo.placa == 'NVB512'), isTrue);
    expect(lista.any((c) => c.vehiculo.placa == 'TCH845'), isTrue);
    expect(lista.any((c) => c.vehiculo.placa == 'RSD963'), isTrue);

    final abc = lista.firstWhere((c) => c.vehiculo.placa == 'ABC123');
    expect(abc.tieneDeudas, isTrue);
    expect(abc.deudas.length, 3);
    expect(abc.conductor.brevete.estado, EstadoBrevete.vencido);

    final xyz = lista.firstWhere((c) => c.vehiculo.placa == 'XYZ456');
    expect(xyz.tieneDeudas, isFalse);
    expect(xyz.conductor.brevete.estado, EstadoBrevete.vigente);
  });

  test('todos los vehículos tienen propietario y datos técnicos', () async {
    final raw = await File('assets/data/vehiculos.json').readAsString();
    final data = jsonDecode(raw) as Map<String, dynamic>;
    final lista = (data['vehiculos'] as List<dynamic>)
        .map((e) => ConsultaVehiculo.fromJson(e as Map<String, dynamic>))
        .toList();

    for (final c in lista) {
      expect(c.propietario, isNotNull, reason: c.vehiculo.placa);
      expect(c.propietario!.nombreCompleto, isNotEmpty);
      expect(c.vehiculo.motor, isNotNull, reason: c.vehiculo.placa);
      expect(c.vehiculo.serie, isNotNull);
      expect(c.vehiculo.asientos, isNotNull);
    }
  });

  test('las pólizas se leen con su estado de vigencia', () async {
    final raw = await File('assets/data/vehiculos.json').readAsString();
    final data = jsonDecode(raw) as Map<String, dynamic>;
    final lista = (data['vehiculos'] as List<dynamic>)
        .map((e) => ConsultaVehiculo.fromJson(e as Map<String, dynamic>))
        .toList();

    ConsultaVehiculo porPlaca(String placa) =>
        lista.firstWhere((c) => c.vehiculo.placa == placa);

    final abc = porPlaca('ABC123');
    expect(abc.tienePoliza, isTrue);
    expect(abc.numeroPoliza, 'POL-123456');
    expect(abc.poliza!.aseguradora, 'BISA Seguros');
    expect(abc.poliza!.estado, EstadoVigencia.vigente);
    expect(abc.poliza!.prima, 1450);

    // Casos de póliza por vencer, vencida y sin póliza.
    expect(porPlaca('JKL789').poliza!.estado, EstadoVigencia.porVencer);
    expect(porPlaca('PQR357').poliza!.estado, EstadoVigencia.vencido);
    expect(porPlaca('STU468').poliza, isNull);
    expect(porPlaca('STU468').tienePoliza, isFalse);

    // Propietario empresa.
    expect(porPlaca('RSD963').propietario!.esEmpresa, isTrue);
  });
}

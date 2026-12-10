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
    expect(lista.any((c) => c.vehiculo.placa == '2468LMN'), isTrue);
    expect(lista.any((c) => c.vehiculo.placa == '1240ABC'), isTrue);
    // Vehículos nuevos de la BD ampliada.
    expect(lista.any((c) => c.vehiculo.placa == '5120NVB'), isTrue);
    expect(lista.any((c) => c.vehiculo.placa == '8450TCH'), isTrue);
    expect(lista.any((c) => c.vehiculo.placa == '9630RSD'), isTrue);

    // Todas las placas usan el formato boliviano: 4 números + 3 letras.
    final formatoBoliviano = RegExp(r'^[0-9]{4}[A-Z]{3}$');
    for (final c in lista) {
      expect(
        formatoBoliviano.hasMatch(c.vehiculo.placa),
        isTrue,
        reason: 'Placa con formato inválido: ${c.vehiculo.placa}',
      );
    }

    final abc = lista.firstWhere((c) => c.vehiculo.placa == '1234ABC');
    expect(abc.tieneDeudas, isTrue);
    expect(abc.deudas.length, 3);
    expect(abc.conductor.brevete.estado, EstadoBrevete.vencido);

    final xyz = lista.firstWhere((c) => c.vehiculo.placa == '5678XYZ');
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

    final abc = porPlaca('1234ABC');
    expect(abc.tienePoliza, isTrue);
    expect(abc.numeroPoliza, 'POL-123456');
    expect(abc.poliza!.aseguradora, 'BISA Seguros');
    expect(abc.poliza!.estado, EstadoVigencia.vigente);
    expect(abc.poliza!.prima, 1450);

    // Casos de póliza por vencer, vencida y sin póliza.
    expect(porPlaca('1111JKL').poliza!.estado, EstadoVigencia.porVencer);
    expect(porPlaca('3579PQR').poliza!.estado, EstadoVigencia.vencido);
    expect(porPlaca('4680STU').poliza, isNull);
    expect(porPlaca('4680STU').tienePoliza, isFalse);

    // Propietario empresa.
    expect(porPlaca('9630RSD').propietario!.esEmpresa, isTrue);
  });
}

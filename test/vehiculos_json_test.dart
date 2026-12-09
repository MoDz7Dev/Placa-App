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

    expect(lista.length, 11);
    expect(lista.any((c) => c.vehiculo.placa == 'LMN246'), isTrue);
    expect(lista.any((c) => c.vehiculo.placa == 'ABC124'), isTrue);

    final abc = lista.firstWhere((c) => c.vehiculo.placa == 'ABC123');
    expect(abc.tieneDeudas, isTrue);
    expect(abc.deudas.length, 3);
    expect(abc.conductor.brevete.estado, EstadoBrevete.vencido);

    final xyz = lista.firstWhere((c) => c.vehiculo.placa == 'XYZ456');
    expect(xyz.tieneDeudas, isFalse);
    expect(xyz.conductor.brevete.estado, EstadoBrevete.vigente);
  });
}

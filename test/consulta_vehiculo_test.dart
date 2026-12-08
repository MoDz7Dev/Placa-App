import 'package:flutter_test/flutter_test.dart';
import 'package:placa_app/data/models/consulta_vehiculo.dart';

void main() {
  group('Brevete.estado', () {
    Brevete breveteQueVence(DateTime fecha) => Brevete(
          numero: 'SC-1',
          categoria: 'Particular',
          vencimiento: fecha,
        );

    test('vigente cuando faltan más de 30 días', () {
      final b = breveteQueVence(DateTime.now().add(const Duration(days: 400)));
      expect(b.estado, EstadoBrevete.vigente);
      expect(b.diasRestantes, greaterThan(30));
    });

    test('por vencer cuando faltan 30 días o menos', () {
      final b = breveteQueVence(DateTime.now().add(const Duration(days: 15)));
      expect(b.estado, EstadoBrevete.porVencer);
    });

    test('vencido cuando la fecha ya pasó', () {
      final b =
          breveteQueVence(DateTime.now().subtract(const Duration(days: 10)));
      expect(b.estado, EstadoBrevete.vencido);
      expect(b.diasRestantes, lessThan(0));
    });

    test('vence hoy cuenta como por vencer (0 días)', () {
      final b = breveteQueVence(DateTime.now());
      expect(b.diasRestantes, 0);
      expect(b.estado, EstadoBrevete.porVencer);
    });

    test('fromJson acepta vencimientoDias (relativo a hoy)', () {
      final b = Brevete.fromJson(
        {'numero': 'X', 'categoria': 'Particular', 'vencimientoDias': 400},
      );
      expect(b.estado, EstadoBrevete.vigente);
    });
  });

  group('ConsultaVehiculo', () {
    ConsultaVehiculo construir(List<Deuda> deudas) => ConsultaVehiculo(
          vehiculo: const Vehiculo(
            placa: 'ABC123',
            marca: 'Suzuki',
            modelo: 'Jimny',
            anio: 2020,
            color: 'Azul',
            tipo: 'Camioneta',
          ),
          conductor: Conductor(
            nombreCompleto: 'Juan Pérez',
            ci: '1234567 SC',
            brevete: Brevete(
              numero: 'SC-1',
              categoria: 'Particular',
              vencimiento: DateTime.now().add(const Duration(days: 365)),
            ),
          ),
          deudas: deudas,
        );

    test('sin deudas: total 0 y tieneDeudas false', () {
      final c = construir(const []);
      expect(c.tieneDeudas, isFalse);
      expect(c.totalDeuda, 0);
      expect(c.deudasPendientes, isEmpty);
    });

    test('suma solo las deudas no pagadas', () {
      final c = construir(const [
        Deuda(concepto: 'RUAT', monto: 350, tipo: TipoDeuda.impuesto),
        Deuda(concepto: 'Multa', monto: 200, tipo: TipoDeuda.multa),
        Deuda(concepto: 'Peaje', monto: 30, tipo: TipoDeuda.peaje, pagada: true),
      ]);
      expect(c.tieneDeudas, isTrue);
      expect(c.deudasPendientes.length, 2);
      expect(c.totalDeuda, 550);
    });

    test('fromJson/toJson (round-trip) conserva los datos', () {
      final original = construir(const [
        Deuda(concepto: 'RUAT', monto: 350, tipo: TipoDeuda.impuesto),
      ]);
      final copia = ConsultaVehiculo.fromJson(original.toJson());
      expect(copia.vehiculo.placa, original.vehiculo.placa);
      expect(copia.conductor.nombreCompleto, original.conductor.nombreCompleto);
      expect(copia.deudas.length, original.deudas.length);
      expect(copia.totalDeuda, original.totalDeuda);
    });
  });
}

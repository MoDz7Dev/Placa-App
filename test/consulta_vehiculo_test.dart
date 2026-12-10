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

  group('Poliza', () {
    Poliza polizaQueVence(DateTime vencimiento) => Poliza(
          aseguradora: 'BISA Seguros',
          inicio: DateTime.now().subtract(const Duration(days: 300)),
          vencimiento: vencimiento,
        );

    test('vigente cuando faltan más de 30 días', () {
      final p = polizaQueVence(DateTime.now().add(const Duration(days: 200)));
      expect(p.estado, EstadoVigencia.vigente);
      expect(p.vigente, isTrue);
      expect(p.diasRestantes, greaterThan(30));
    });

    test('por vencer cuando faltan 30 días o menos', () {
      final p = polizaQueVence(DateTime.now().add(const Duration(days: 10)));
      expect(p.estado, EstadoVigencia.porVencer);
      expect(p.vigente, isTrue);
    });

    test('vencida cuando la fecha ya pasó', () {
      final p =
          polizaQueVence(DateTime.now().subtract(const Duration(days: 5)));
      expect(p.estado, EstadoVigencia.vencido);
      expect(p.vigente, isFalse);
    });

    test('una póliza inactiva cuenta como vencida', () {
      final p = Poliza(
        aseguradora: 'Alianza Seguros',
        inicio: DateTime.now(),
        vencimiento: DateTime.now().add(const Duration(days: 300)),
        activa: false,
      );
      expect(p.estado, EstadoVigencia.vencido);
    });

    test('fromJson acepta inicioDias y vencimientoDias', () {
      final p = Poliza.fromJson({
        'aseguradora': 'Nacional Seguros',
        'cobertura': 'Todo riesgo',
        'inicioDias': -100,
        'vencimientoDias': 400,
        'prima': 2500,
      });
      expect(p.estado, EstadoVigencia.vigente);
      expect(p.prima, 2500);
      expect(p.cobertura, 'Todo riesgo');
    });
  });

  group('Propietario', () {
    test('esEmpresa distingue personas de empresas', () {
      const persona = Propietario(nombreCompleto: 'Juan Pérez', ci: '1234567 SC');
      const empresa = Propietario(
        nombreCompleto: 'Transportes Andinos SRL',
        ci: 'NIT 1023456789',
        tipo: 'Empresa',
      );
      expect(persona.esEmpresa, isFalse);
      expect(empresa.esEmpresa, isTrue);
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

    test('round-trip conserva propietario, póliza y datos técnicos', () {
      final original = ConsultaVehiculo(
        vehiculo: const Vehiculo(
          placa: 'ABC123',
          marca: 'Suzuki',
          modelo: 'Jimny 4x4',
          anio: 2019,
          color: 'Azul',
          tipo: 'Camioneta',
          poliza: 'POL-123456',
          motor: 'K14B-1189345',
          serie: 'JS3JB74V0K4100231',
          asientos: 4,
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
        propietario: const Propietario(
          nombreCompleto: 'María López',
          ci: '9988776 SC',
          telefono: '+591 711-22334',
        ),
        poliza: Poliza(
          aseguradora: 'BISA Seguros',
          cobertura: 'Responsabilidad civil + robo total',
          inicio: DateTime.now().subtract(const Duration(days: 300)),
          vencimiento: DateTime.now().add(const Duration(days: 65)),
          prima: 1450,
        ),
      );

      final copia = ConsultaVehiculo.fromJson(original.toJson());
      expect(copia.propietario?.nombreCompleto, 'María López');
      expect(copia.propietario?.telefono, '+591 711-22334');
      expect(copia.poliza?.aseguradora, 'BISA Seguros');
      expect(copia.poliza?.prima, 1450);
      expect(copia.numeroPoliza, 'POL-123456');
      expect(copia.tienePoliza, isTrue);
      expect(copia.vehiculo.motor, 'K14B-1189345');
      expect(copia.vehiculo.asientos, 4);
    });

    test('sin propietario ni póliza no rompe el parseo', () {
      final copia = ConsultaVehiculo.fromJson(construir(const []).toJson());
      expect(copia.propietario, isNull);
      expect(copia.poliza, isNull);
      expect(copia.tienePoliza, isFalse);
    });
  });
}

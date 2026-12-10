import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:placa_app/data/models/consulta_vehiculo.dart';
import 'package:placa_app/presentation/screens/car_info_screen.dart';

ConsultaVehiculo _consulta({bool conPoliza = true}) => ConsultaVehiculo(
  vehiculo: const Vehiculo(
    placa: '1234ABC',
    marca: 'Suzuki',
    modelo: 'Jimny 4x4',
    anio: 2019,
    color: 'Azul',
    tipo: 'Camioneta',
    clase: 'Camioneta 4x4',
    uso: 'Particular',
    combustible: 'Gasolina',
    cilindraje: 1462,
    asientos: 4,
    motor: 'K14B-1189345',
    serie: 'JS3JB74V0K4100231',
    poliza: 'POL-123456',
    copo: '12345678',
  ),
  conductor: Conductor(
    nombreCompleto: 'Juan Pérez Mamani',
    ci: '8845123 SC',
    telefono: '+591 700-12345',
    brevete: Brevete(
      numero: 'SC-445566',
      categoria: 'Particular',
      vencimiento: DateTime.now().add(const Duration(days: 365)),
    ),
  ),
  propietario: const Propietario(
    nombreCompleto: 'María López Vargas',
    ci: '9988776 SC',
    telefono: '+591 711-22334',
    direccion: 'Av. América #123, Cochabamba',
    tipo: 'Persona natural',
  ),
  poliza: conPoliza
      ? Poliza(
          aseguradora: 'BISA Seguros',
          cobertura: 'Responsabilidad civil + robo total',
          inicio: DateTime.now().subtract(const Duration(days: 300)),
          vencimiento: DateTime.now().add(const Duration(days: 65)),
          prima: 1450,
        )
      : null,
  deudas: const [
    Deuda(concepto: 'RUAT 2025', monto: 350, tipo: TipoDeuda.impuesto),
  ],
);

void _usePhoneSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

void main() {
  testWidgets('CarInfoScreen muestra propietario, póliza y datos técnicos', (
    tester,
  ) async {
    _usePhoneSurface(tester);

    await tester.pumpWidget(
      MaterialApp(
        home: CarInfoScreen(
          consulta: _consulta(),
          baseColor: const Color(0xFF2451B2),
        ),
      ),
    );
    await tester.pump();

    // Cabecera: marca grande, VIN y grid de datos técnicos.
    expect(find.text('1234ABC'), findsWidgets);
    expect(find.text('Suzuki'), findsWidgets);
    expect(find.text('Jimny 4x4'), findsWidgets);
    expect(find.text('JS3JB74V0K4100231'), findsWidgets);
    expect(find.text('VIN'), findsOneWidget);
    expect(find.text('Marca'), findsOneWidget);
    expect(find.text('Modelo'), findsOneWidget);
    expect(find.text('Año'), findsOneWidget);

    // Datos del vehículo (más abajo).
    await tester.scrollUntilVisible(find.text('N° motor'), 250);
    expect(find.text('K14B-1189345'), findsOneWidget);

    // Propietario.
    await tester.scrollUntilVisible(find.text('Propietario'), 250);
    expect(find.text('María López Vargas'), findsOneWidget);
    expect(find.text('CI: 9988776 SC'), findsOneWidget);
    expect(find.text('PERSONA NATURAL'), findsOneWidget);

    // Póliza de seguro con su badge de vigencia y prima.
    await tester.scrollUntilVisible(find.text('Póliza de seguro'), 250);
    expect(find.text('BISA Seguros'), findsOneWidget);
    expect(find.text('POL-123456'), findsWidgets);
    // "VIGENTE" aparece en el brevete y también en la póliza.
    expect(find.text('VIGENTE'), findsWidgets);
    expect(find.textContaining('1.450,00'), findsOneWidget);

    expect(tester.takeException(), isNull);
  });

  testWidgets('CarInfoScreen avisa cuando el vehículo no tiene póliza', (
    tester,
  ) async {
    _usePhoneSurface(tester);

    await tester.pumpWidget(
      MaterialApp(
        home: CarInfoScreen(
          consulta: _consulta(conPoliza: false),
          baseColor: const Color(0xFF2451B2),
        ),
      ),
    );
    await tester.pump();

    await tester.scrollUntilVisible(find.text('Póliza de seguro'), 250);
    expect(find.text('Sin póliza de seguro registrada'), findsOneWidget);

    expect(tester.takeException(), isNull);
  });
}

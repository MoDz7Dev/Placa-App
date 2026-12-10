import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:placa_app/data/models/consulta_vehiculo.dart';
import 'package:placa_app/data/services/historial_store.dart';
import 'package:placa_app/presentation/screens/car_info_screen.dart';
import 'package:placa_app/presentation/screens/historial_screen.dart';

/// Historial en memoria: evita tocar SharedPreferences en los tests.
class _HistorialEnMemoria extends HistorialStore {
  _HistorialEnMemoria(this._consultas);

  final List<ConsultaVehiculo> _consultas;

  @override
  Future<List<ConsultaVehiculo>> cargar() async => [..._consultas];

  @override
  Future<List<ConsultaVehiculo>> agregar(ConsultaVehiculo consulta) async {
    _consultas.insert(0, consulta);
    return [..._consultas];
  }

  @override
  Future<void> guardar(List<ConsultaVehiculo> lista) async {
    _consultas
      ..clear()
      ..addAll(lista);
  }

  @override
  Future<void> limpiar() async => _consultas.clear();
}

ConsultaVehiculo _consulta({
  String placa = '1234ABC',
  double deuda = 350,
}) => ConsultaVehiculo(
  vehiculo: Vehiculo(
    placa: placa,
    marca: 'Suzuki',
    modelo: 'Jimny 4x4',
    anio: 2019,
    color: 'Azul',
    tipo: 'Camioneta',
  ),
  conductor: Conductor(
    nombreCompleto: 'Juan Pérez Mamani',
    ci: '8845123 SC',
    brevete: Brevete(
      numero: 'SC-445566',
      categoria: 'Particular',
      vencimiento: DateTime(2027),
    ),
  ),
  deudas: deuda > 0
      ? [Deuda(concepto: 'RUAT 2025', monto: deuda, tipo: TipoDeuda.impuesto)]
      : const [],
);

void _usePhoneSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

Widget _app(HistorialStore store) => MaterialApp(
  home: HistorialScreen(baseColor: const Color(0xFF2451B2), store: store),
);

void main() {
  testWidgets('sin consultas muestra el estado vacío', (tester) async {
    _usePhoneSurface(tester);

    await tester.pumpWidget(_app(_HistorialEnMemoria([])));
    await tester.pumpAndSettle();

    expect(find.text('Aún no has consultado vehículos'), findsOneWidget);
    expect(find.byType(GridView), findsNothing);
    expect(find.byTooltip('Borrar historial'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('muestra una tarjeta por vehículo consultado', (tester) async {
    _usePhoneSurface(tester);

    await tester.pumpWidget(
      _app(
        _HistorialEnMemoria([
          _consulta(placa: '1234ABC'),
          _consulta(placa: '5678XYZ', deuda: 0),
        ]),
      ),
    );
    await tester.pumpAndSettle();

    // Placa, marca + modelo y estado de deudas de cada tarjeta.
    expect(find.text('1234ABC'), findsOneWidget);
    expect(find.text('5678XYZ'), findsOneWidget);
    expect(find.text('Suzuki Jimny 4x4'), findsNWidgets(2));
    expect(find.text('Bs 350,00'), findsOneWidget);
    expect(find.text('Al día'), findsOneWidget);

    // Contador del historial en la barra superior.
    expect(find.text('2'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('al tocar una tarjeta abre la ficha del vehículo', (
    tester,
  ) async {
    _usePhoneSurface(tester);

    await tester.pumpWidget(_app(_HistorialEnMemoria([_consulta()])));
    await tester.pumpAndSettle();

    await tester.tap(find.text('1234ABC'));
    await tester.pumpAndSettle();

    expect(find.byType(CarInfoScreen), findsOneWidget);
    // La ficha muestra los datos del vehículo de la consulta guardada.
    expect(find.text('Marca'), findsOneWidget);
    expect(find.text('Jimny 4x4'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('el botón de borrar vacía el historial tras confirmar', (
    tester,
  ) async {
    _usePhoneSurface(tester);
    final store = _HistorialEnMemoria([_consulta()]);

    await tester.pumpWidget(_app(store));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Borrar historial'));
    await tester.pumpAndSettle();
    expect(find.text('¿Borrar el historial?'), findsOneWidget);

    await tester.tap(find.text('Borrar'));
    await tester.pumpAndSettle();

    expect(find.text('Aún no has consultado vehículos'), findsOneWidget);
    expect(store.cargar(), completion(isEmpty));
    expect(tester.takeException(), isNull);
  });
}

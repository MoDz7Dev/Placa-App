import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:placa_app/data/models/consulta_vehiculo.dart';
import 'package:placa_app/data/repositories/vehiculo_repository.dart';
import 'package:placa_app/data/services/historial_store.dart';
import 'package:placa_app/presentation/screens/car_info_screen.dart';
import 'package:placa_app/presentation/screens/placa_entry_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Repositorio falso: responde al instante y sin latencia simulada.
class _RepoFalso implements VehiculoRepository {
  _RepoFalso(this.consulta);

  final ConsultaVehiculo consulta;

  @override
  Future<ConsultaVehiculo?> consultarPorPlaca(String criterio) async =>
      consulta;

  @override
  Future<bool> registrarVehiculo(ConsultaVehiculo registro) async => true;
}

ConsultaVehiculo _consultaPrueba() => ConsultaVehiculo(
  vehiculo: const Vehiculo(
    placa: '1234ABC',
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
);

/// Pantalla tipo teléfono para medir con proporciones reales.
void _usePhoneSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    // El repositorio mezcla la BD de assets con los registros locales.
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('buscar por placa abre la ficha del vehículo', (tester) async {
    _usePhoneSurface(tester);

    await tester.pumpWidget(
      const MaterialApp(home: PlateEntryScreen(baseColor: Color(0xFF2451B2))),
    );
    await tester.pump();

    // Se escribe la placa con guion: el repositorio debe normalizarla.
    await tester.enterText(find.byType(TextFormField), '1234-ABC');
    await tester.pump();

    await tester.tap(find.text('Buscar'));
    await tester.pump();

    // Latencia simulada del repositorio + animación de la ruta.
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(CarInfoScreen), findsOneWidget);
    expect(find.text('Suzuki'), findsWidgets);
    expect(find.text('Jimny 4x4'), findsWidgets);

    // El propietario y la póliza vienen de la BD cargada.
    await tester.scrollUntilVisible(find.text('Póliza de seguro'), 250);
    expect(find.text('BISA Seguros'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Propietario'), -250);
    expect(find.text('Juan Pérez Mamani'), findsWidgets);
  });

  testWidgets('una placa inexistente muestra la pantalla sin resultados', (
    tester,
  ) async {
    _usePhoneSurface(tester);

    await tester.pumpWidget(
      const MaterialApp(home: PlateEntryScreen(baseColor: Color(0xFF2451B2))),
    );
    await tester.pump();

    await tester.enterText(find.byType(TextFormField), '9999ZZZ');
    await tester.pump();

    await tester.tap(find.text('Buscar'));
    await tester.pump();

    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(CarInfoScreen), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('una búsqueda exitosa se guarda en el historial', (tester) async {
    _usePhoneSurface(tester);

    await tester.pumpWidget(
      MaterialApp(
        home: PlateEntryScreen(
          baseColor: const Color(0xFF2451B2),
          repository: _RepoFalso(_consultaPrueba()),
        ),
      ),
    );
    await tester.pump();

    await tester.enterText(find.byType(TextFormField), '1234ABC');
    await tester.pump();

    await tester.tap(find.text('Buscar'));
    await tester.pump(); // ejecuta la consulta
    await tester.pump(const Duration(milliseconds: 100)); // guarda el historial
    await tester.pump(const Duration(milliseconds: 400)); // animación de ruta
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(CarInfoScreen), findsOneWidget);

    // La consulta quedó registrada en el historial local.
    final historial = await HistorialStore().cargar();
    expect(historial.length, 1);
    expect(historial.single.vehiculo.placa, '1234ABC');
  });
}

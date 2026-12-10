import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:placa_app/presentation/screens/car_info_screen.dart';
import 'package:placa_app/presentation/screens/placa_entry_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

    // Se muestra el atajo con placas de prueba.
    expect(find.text('Placas de prueba'), findsOneWidget);

    // Se escribe la placa con guion: el repositorio debe normalizarla.
    await tester.enterText(find.byType(TextFormField), 'ABC-123');
    await tester.pump();

    await tester.tap(find.text('Buscar'));
    await tester.pump();

    // Latencia simulada del repositorio + animación de la ruta.
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(CarInfoScreen), findsOneWidget);
    expect(find.text('Suzuki Jimny 4x4 · 2019'), findsOneWidget);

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

    await tester.enterText(find.byType(TextFormField), 'ZZZ999');
    await tester.pump();

    await tester.tap(find.text('Buscar'));
    await tester.pump();

    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(CarInfoScreen), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

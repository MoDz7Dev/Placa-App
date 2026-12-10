import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:placa_app/presentation/screens/home_screen.dart';
import 'package:placa_app/presentation/widgets/hero_ellipse_slide.dart';
import 'package:placa_app/presentation/widgets/plate_scan_slide.dart';

/// Configura una pantalla tipo teléfono para que los slides se midan con
/// proporciones reales (y así detectar cualquier overflow de layout).
void _usePhoneSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(1170, 2532); // iPhone 13
  tester.view.devicePixelRatio = 3.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

void main() {
  testWidgets(
    'HeroEllipseSlide arranca el auto y queda con el motor encendido',
    (tester) async {
      _usePhoneSurface(tester);

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: HeroEllipseSlide(
              logo: 'assets/images/cultiva_+_blanco.png',
              carImage: 'assets/images/auto_suzuki.png',
              title: 'Controla el seguro de tu coche',
              subtitle: 'Resuelve los problemas de tu auto.',
              color: Color(0xFF2C5282),
            ),
          ),
        ),
      );

      // Textos del slide visibles.
      expect(find.text('Controla el seguro de tu coche'), findsOneWidget);
      expect(find.text('BIENVENIDO A PLACAPP'), findsOneWidget);

      // La imagen del auto del primer slide está montada.
      final Iterable<Image> images = tester.widgetList<Image>(
        find.byType(Image),
      );
      expect(
        images.any(
          (Image img) =>
              img.image is AssetImage &&
              (img.image as AssetImage).assetName ==
                  'assets/images/auto_suzuki.png',
        ),
        isTrue,
      );

      // Se completa la entrada y arranca el motor (humo, faros y vibración).
      await tester.pump(const Duration(milliseconds: 1700));
      await tester.pump(const Duration(milliseconds: 300));

      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('PlateScanSlide escanea, verifica y da el check al encontrar', (
    tester,
  ) async {
    _usePhoneSurface(tester);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: PlateScanSlide(
            title: 'Escanea la placa al instante',
            subtitle: 'Encuentra los datos del vehículo de tu preferencia con un solo escaneo.',
            color: Color(0xFF2451B2),
          ),
        ),
      ),
    );

    await tester.pump();

    // Fase 1: barrido del láser.
    expect(find.text('Escaneando placa...'), findsOneWidget);
    expect(find.text('1234-ABC'), findsOneWidget);

    // Fase 2: verificación (~0.59 del ciclo).
    await tester.pump(const Duration(milliseconds: 2000));
    expect(find.text('Verificando placa...'), findsOneWidget);

    // Fase 3: datos encontrados + check (~0.82 del ciclo).
    await tester.pump(const Duration(milliseconds: 800));
    expect(find.text('¡Datos del vehículo encontrados!'), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);

    expect(tester.takeException(), isNull);
  });

  testWidgets('HomeScreen muestra los 3 slides del onboarding sin overflows', (
    tester,
  ) async {
    _usePhoneSurface(tester);

    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    await tester.pump();

    // Slide 1: portada con el auto animado.
    expect(find.text('Controla el seguro de tu coche'), findsOneWidget);

    // Slide 2: mapa animado con las cards de vehículos.
    await tester.drag(find.byType(PageView), const Offset(-500, 0));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Localiza tu vehículo al instante'), findsOneWidget);

    // Slide 3: escaneo de placa + botón "Comenzar".
    await tester.drag(find.byType(PageView), const Offset(-500, 0));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Escanea la placa al instante'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Comenzar'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

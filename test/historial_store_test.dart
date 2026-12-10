import 'package:flutter_test/flutter_test.dart';
import 'package:placa_app/data/models/consulta_vehiculo.dart';
import 'package:placa_app/data/services/historial_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  ConsultaVehiculo consulta(String placa) => ConsultaVehiculo(
    vehiculo: Vehiculo(
      placa: placa,
      marca: 'X',
      modelo: 'Y',
      anio: 2020,
      color: 'Z',
      tipo: 'Automóvil',
    ),
    conductor: Conductor(
      nombreCompleto: 'Nombre Prueba',
      ci: '1234567 SC',
      brevete: Brevete(
        numero: 'SC-000',
        categoria: 'Particular',
        vencimiento: DateTime(2027),
      ),
    ),
  );

  test('cargar devuelve una lista vacía cuando no hay historial', () async {
    expect(await HistorialStore().cargar(), isEmpty);
  });

  test('agregar deja la consulta más reciente primero', () async {
    final store = HistorialStore();
    await store.agregar(consulta('1234AAA'));
    await store.agregar(consulta('5678BBB'));

    // Otra instancia lee lo persistido en SharedPreferences.
    final lista = await HistorialStore().cargar();
    expect(lista.map((c) => c.vehiculo.placa), ['5678BBB', '1234AAA']);
  });

  test('agregar la misma placa no duplica y la mueve al inicio', () async {
    final store = HistorialStore();
    await store.agregar(consulta('1234AAA'));
    await store.agregar(consulta('5678BBB'));
    await store.agregar(consulta('1234aaa')); // misma placa, otra caja

    final lista = await store.cargar();
    expect(lista.length, 2);
    expect(lista.first.vehiculo.placa, '1234aaa');
    expect(lista.last.vehiculo.placa, '5678BBB');
  });

  test('no guarda más consultas que HistorialStore.maximo', () async {
    final store = HistorialStore();
    final total = HistorialStore.maximo + 5;
    for (var i = 0; i < total; i++) {
      await store.agregar(consulta('PLACA${i.toString().padLeft(3, '0')}'));
    }

    final lista = await store.cargar();
    expect(lista.length, HistorialStore.maximo);
    // Se conservan las últimas y se descartan las más antiguas.
    expect(lista.first.vehiculo.placa, 'PLACA028');
    expect(lista.last.vehiculo.placa, 'PLACA005');
  });

  test('cargar conserva propietario, póliza y deudas de la consulta', () async {
    final store = HistorialStore();
    await store.agregar(
      ConsultaVehiculo(
        vehiculo: const Vehiculo(
          placa: '1234ABC',
          marca: 'Suzuki',
          modelo: 'Jimny 4x4',
          anio: 2019,
          color: 'Azul',
          tipo: 'Camioneta',
          poliza: 'POL-123456',
          imagen: 'assets/images/auto_suzuki.png',
        ),
        conductor: Conductor(
          nombreCompleto: 'Juan Pérez',
          ci: '8845123 SC',
          brevete: Brevete(
            numero: 'SC-445566',
            categoria: 'Particular',
            vencimiento: DateTime(2027),
          ),
        ),
        propietario: const Propietario(
          nombreCompleto: 'María López',
          ci: '9988776 SC',
        ),
        deudas: const [
          Deuda(concepto: 'RUAT 2025', monto: 350, tipo: TipoDeuda.impuesto),
        ],
      ),
    );

    final guardada = (await store.cargar()).single;
    expect(guardada.vehiculo.marca, 'Suzuki');
    expect(guardada.vehiculo.imagen, 'assets/images/auto_suzuki.png');
    expect(guardada.propietario?.nombreCompleto, 'María López');
    expect(guardada.numeroPoliza, 'POL-123456');
    expect(guardada.totalDeuda, 350);
  });

  test('limpiar borra todo el historial', () async {
    final store = HistorialStore();
    await store.agregar(consulta('1234AAA'));
    await store.limpiar();

    expect(await store.cargar(), isEmpty);
  });
}

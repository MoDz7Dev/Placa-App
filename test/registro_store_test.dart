import 'package:flutter_test/flutter_test.dart';
import 'package:placa_app/data/models/consulta_vehiculo.dart';
import 'package:placa_app/data/services/registros_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  ConsultaVehiculo registro(String placa) => ConsultaVehiculo(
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

  test('agregar guarda y cargar devuelve el registro', () async {
    final store = RegistrosStore();
    await store.agregar(registro('AAA111'));
    final lista = await store.cargar();
    expect(lista.length, 1);
    expect(lista.first.vehiculo.placa, 'AAA111');
  });

  test('agregar la misma placa reemplaza (no duplica)', () async {
    final store = RegistrosStore();
    await store.agregar(registro('AAA111'));
    await store.agregar(registro('AAA111'));
    final lista = await store.cargar();
    expect(lista.length, 1);
  });
}
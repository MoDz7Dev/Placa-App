import 'package:flutter_test/flutter_test.dart';
import 'package:placa_app/data/services/plate_parser.dart';

void main() {
  group('PlateParser.extraer', () {
    test('lee una placa con formato letras+dígitos', () {
      expect(PlateParser.extraer('ABC123'), 'ABC123');
    });

    test('ignora espacios y minúsculas', () {
      expect(PlateParser.extraer('abc 123'), 'ABC123');
    });

    test('limpia separadores como guiones', () {
      expect(PlateParser.extraer('Placa: ABC-123'), 'ABC123');
    });

    test('detecta formato dígitos+letras', () {
      expect(PlateParser.extraer('123ABC'), '123ABC');
    });

    test('detecta formato 4 dígitos + 3 letras', () {
      expect(PlateParser.extraer('1234 ABC'), '1234ABC');
    });

    test('encuentra la placa dentro de una frase', () {
      expect(PlateParser.extraer('Matrícula ABC 123 registrada'), 'ABC123');
    });

    test('devuelve null si no hay placa', () {
      expect(PlateParser.extraer('sin matrícula aquí'), isNull);
    });

    test('no confunde palabras con números (evita falsos positivos)', () {
      expect(PlateParser.extraer('HOLA MUNDO 2024'), isNull);
    });
  });

  group('PlateParser.extraerDeLineas', () {
    test('devuelve la primera placa entre varias líneas', () {
      expect(
        PlateParser.extraerDeLineas(['TOYOTA', 'abc 123', 'otra cosa']),
        'ABC123',
      );
    });

    test('devuelve null si ninguna línea tiene placa', () {
      expect(PlateParser.extraerDeLineas(['hola', 'mundo']), isNull);
    });
  });
}

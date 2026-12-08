import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:placa_app/data/services/plate_parser.dart';

/// Lee la placa de matrícula de una foto usando ML Kit (OCR on-device).
///
/// Es la única pieza acoplada al plugin: si algún día se cambia de motor
/// de OCR, solo se reemplaza esta clase y el resto de la app no se toca.
class PlateOcrService {
  /// Devuelve la placa detectada (normalizada, sin espacios) o `null`.
  Future<String?> reconocerPlaca(String imagePath) async {
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      final reconocido = await recognizer.processImage(inputImage);
      return _extraerPlaca(reconocido);
    } finally {
      await recognizer.close();
    }
  }

  String? _extraerPlaca(RecognizedText reconocido) {
    final lineas = <String>[
      for (final bloque in reconocido.blocks)
        for (final linea in bloque.lines) linea.text,
    ];
    // 1) Buscamos por línea (más preciso); 2) respaldo en todo el texto.
    return PlateParser.extraerDeLineas(lineas) ??
        PlateParser.extraer(reconocido.text);
  }
}

/// Utilidades para extraer una placa de matrícula de un texto reconocido por OCR.
///
/// Es lógica pura (sin ML Kit ni Flutter) para poder testearla fácilmente.
class PlateParser {
  PlateParser._(); // no instanciable: solo métodos estáticos.

  /// Formatos típicos de placa (letras + dígitos), con un separador opcional
  /// (espacio o guion) entre los dos grupos. Los `\b` evitan falsos positivos
  /// dentro de palabras más largas (p.ej. "MUNDO 2024").
  static final RegExp _patron = RegExp(
    r'\b(?:[A-Z]{3}[\s-]?[0-9]{3}'
    r'|[0-9]{3}[\s-]?[A-Z]{3}'
    r'|[A-Z]{3}[\s-]?[0-9]{4}'
    r'|[0-9]{4}[\s-]?[A-Z]{3})\b',
  );

  static final RegExp _separadores = RegExp(r'[\s-]');

  /// Devuelve la primera placa encontrada en el texto, o `null`.
  static String? extraer(String texto) {
    final match = _patron.firstMatch(texto.toUpperCase());
    if (match == null) return null;
    // Quitamos el separador ("ABC 123" -> "ABC123").
    return match.group(0)!.replaceAll(_separadores, '');
  }

  /// Busca la primera placa entre varias líneas (en orden).
  static String? extraerDeLineas(Iterable<String> lineas) {
    for (final linea in lineas) {
      final placa = extraer(linea);
      if (placa != null) return placa;
    }
    return null;
  }
}

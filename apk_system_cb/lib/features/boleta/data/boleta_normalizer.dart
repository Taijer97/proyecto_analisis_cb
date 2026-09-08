/// Normaliza el texto crudo del OCR antes de parsearlo.
/// Corrige errores comunes de reconocimiento en boletas MINEDU Perú.
class BoletaNormalizer {
  /// Normaliza una línea individual de texto OCR.
  static String normalizeLine(String line) {
    String s = line.trim();

    // Eliminar códigos (cid:XX) generados por fuentes no mapeadas en PDFs
    s = s.replaceAll(RegExp(r'\(cid:\d+\)'), '');

    // Corregir letra O reconocida como 0 en contexto numérico
    // Ej: S/35OO.7O → S/3500.70
    s = s.replaceAllMapped(
      RegExp(r'(\d)O(\d|\.)', caseSensitive: true),
      (m) => '${m[1]}0${m[2]}',
    );
    s = s.replaceAllMapped(
      RegExp(r'(\.|\d)O(\d)', caseSensitive: true),
      (m) => '${m[1]}0${m[2]}',
    );

    // Corregir "l" (ele) reconocida como "1" en palabras
    // (solo en contexto de letras, no en números)

    // Normalizar símbolo de sol peruano
    s = s.replaceAll('S/', 'S/');
    s = s.replaceAll('S /', 'S/');
    s = s.replaceAll('s/', 'S/');

    // Quitar espacios extra dentro de montos: "S/ 400.00" → "S/400.00"
    s = s.replaceAll(RegExp(r'S/\s+'), 'S/');

    // Normalizar guiones
    s = s.replaceAll('–', '-').replaceAll('—', '-');

    // Normalizar puntos en palabras clave con puntos (D.N.I)
    // No los quitamos, los mantenemos para búsqueda

    return s.trim();
  }

  /// Normaliza una lista de líneas
  static List<String> normalizeLines(List<String> lines) {
    return lines
        .map(normalizeLine)
        .where((l) => l.isNotEmpty)
        .toList();
  }

  /// Parsea un monto en formato S/X,XXX.XX o S/X.XX → double
  static double? parseMonto(String raw) {
    // Quitar símbolo sol y espacios
    String s = raw.replaceAll(RegExp(r'S[/\\]\s*'), '').trim();
    // Quitar puntos de miles y reemplazar coma decimal por punto
    // Formato peruano: 3,500.70 → 3500.70
    // Formato alternativo: 3.500,70 → 3500.70
    if (s.contains(',') && s.contains('.')) {
      // 3,500.70 → eliminar coma, conservar punto
      s = s.replaceAll(',', '');
    } else if (s.contains(',') && !s.contains('.')) {
      // 3500,70 → reemplazar coma por punto
      s = s.replaceAll(',', '.');
    }
    // Quitar cualquier carácter no numérico excepto el punto decimal
    s = s.replaceAll(RegExp(r'[^\d.]'), '');
    return double.tryParse(s);
  }
}

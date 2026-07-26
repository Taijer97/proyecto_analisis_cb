import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

/// Wrapper del reconocedor de texto de Google ML Kit.
/// Devuelve el [RecognizedText] completo (con coordenadas)
/// para que el parser pueda separar columnas por posición X.
class BoletaOcrService {
  static final TextRecognizer _recognizer = TextRecognizer(
    script: TextRecognitionScript.latin,
  );

  /// Extrae texto de la imagen en [imageFile].
  /// Devuelve el [RecognizedText] completo con bloques y coordenadas.
  static Future<RecognizedText> extractText(File imageFile) async {
    try {
      final inputImage = InputImage.fromFile(imageFile);
      final RecognizedText result = await _recognizer.processImage(inputImage);
      debugPrint('[BoletaOcr] Bloques detectados: ${result.blocks.length}');
      return result;
    } catch (e) {
      debugPrint('[BoletaOcr] Error en OCR: $e');
      rethrow;
    }
  }

  /// Devuelve solo el texto plano ordenado por posición vertical (Y).
  /// Útil para debug y búsqueda de keywords simples.
  static String extractPlainText(RecognizedText recognizedText) {
    final lines = recognizedText.blocks
        .expand((block) => block.lines)
        .toList()
      ..sort((a, b) => a.boundingBox.top.compareTo(b.boundingBox.top));
    return lines.map((l) => l.text.trim()).where((t) => t.isNotEmpty).join('\n');
  }

  /// Obtener el ancho de imagen desde el primer bloque con bounding box válido.
  /// Usado para separar columnas INGRESOS/DESCUENTOS por posición X.
  static double estimateImageWidth(RecognizedText recognizedText) {
    double maxRight = 0;
    for (final block in recognizedText.blocks) {
      if (block.boundingBox.right > maxRight) {
        maxRight = block.boundingBox.right;
      }
    }
    return maxRight > 0 ? maxRight : 800; // fallback 800px
  }

  static void dispose() => _recognizer.close();
}

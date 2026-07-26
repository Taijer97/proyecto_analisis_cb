import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

/// Preprocesa la imagen de la boleta antes de enviarla al OCR.
/// Aplica escala de grises, aumento de contraste y redimensionado
/// para maximizar la precisión de ML Kit.
class BoletaPreprocessor {
  /// Procesa la imagen en [imagePath] y devuelve un [File] temporal.
  static Future<File> process(String imagePath) async {
    try {
      final bytes = await File(imagePath).readAsBytes();
      img.Image? original = img.decodeImage(bytes);

      if (original == null) {
        debugPrint('[BoletaPreprocessor] No se pudo decodificar la imagen.');
        return File(imagePath); // devolver original si falla
      }

      // 1. Escalar a un ancho de 1400px para mayor nitidez en OCR
      //    (mantener aspect ratio)
      if (original.width < 1400) {
        original = img.copyResize(original, width: 1400);
      }

      // 2. Convertir a escala de grises
      img.Image grayscale = img.grayscale(original);

      // 3. Aumentar contraste para texto más nítido
      img.Image contrasted = img.adjustColor(
        grayscale,
        contrast: 1.4,
        brightness: 1.05,
      );

      // 4. Guardar imagen procesada en directorio temporal
      final tempDir = await getTemporaryDirectory();
      final outputPath = '${tempDir.path}/boleta_processed_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final outputFile = File(outputPath);
      await outputFile.writeAsBytes(img.encodeJpg(contrasted, quality: 95));

      debugPrint('[BoletaPreprocessor] Imagen procesada: $outputPath');
      return outputFile;
    } catch (e) {
      debugPrint('[BoletaPreprocessor] Error al procesar imagen: $e');
      return File(imagePath); // fallback a la imagen original
    }
  }

  /// Limpia archivos temporales generados por el preprocesador
  static Future<void> cleanTemp() async {
    try {
      final tempDir = await getTemporaryDirectory();
      final files = tempDir
          .listSync()
          .whereType<File>()
          .where((f) => f.path.contains('boleta_processed_'));
      for (final file in files) {
        await file.delete();
      }
    } catch (_) {}
  }
}

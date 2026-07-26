import 'dart:io';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart' as pdf;

import '../data/boleta_field_accumulator.dart';
import '../data/boleta_normalizer.dart';
import '../data/boleta_validator.dart';
import '../domain/boleta_model.dart';
import '../providers/boleta_providers.dart';
import 'boleta_review_sheet.dart';

/// Pantalla para subir e importar Boletas de Pago MINEDU EXCLUSIVAMENTE en formato PDF.
class BoletaUploadScreen extends ConsumerStatefulWidget {
  const BoletaUploadScreen({super.key});

  @override
  ConsumerState<BoletaUploadScreen> createState() => _BoletaUploadScreenState();
}

class _BoletaUploadScreenState extends ConsumerState<BoletaUploadScreen> {
  bool _isProcessing = false;
  String? _selectedFileName;
  BoletaModel? _extractedBoleta;
  BoletaValidationResult? _validationResult;
  final BoletaFieldAccumulator _accumulator = BoletaFieldAccumulator();

  // ---------------------------------------------------------------------------
  // Selección y procesamiento EXCLUSIVO de archivo PDF con file_selector (Google official)
  // ---------------------------------------------------------------------------

  Future<void> _pickAndProcessFile() async {
    try {
      const XTypeGroup pdfTypeGroup = XTypeGroup(
        label: 'PDF',
        extensions: <String>['pdf'],
        mimeTypes: <String>['application/pdf'],
      );

      final XFile? file = await openFile(
        acceptedTypeGroups: <XTypeGroup>[pdfTypeGroup],
      );

      if (file == null) return;

      final filePath = file.path;
      final fileName = file.name;
      final isPdf = fileName.toLowerCase().endsWith('.pdf');

      if (!isPdf) {
        _showErrorSnackBar('Únicamente se permiten archivos en formato PDF (.pdf).');
        return;
      }

      setState(() {
        _isProcessing = true;
        _selectedFileName = fileName;
        _extractedBoleta = null;
      });

      _accumulator.reset();

      // Extraer texto vectorial directamente del PDF MINEDU
      final pdfBytes = File(filePath).readAsBytesSync();
      final pdf.PdfDocument pdfDoc = pdf.PdfDocument(inputBytes: pdfBytes);
      final pdf.PdfTextExtractor extractor = pdf.PdfTextExtractor(pdfDoc);
      final String rawText = extractor.extractText();
      pdfDoc.dispose();

      if (rawText.isEmpty) {
        _showErrorSnackBar('El archivo PDF no contiene texto digital legible.');
        setState(() => _isProcessing = false);
        return;
      }

      // Parsear las líneas del PDF
      final lines = rawText.split('\n');

      debugPrint('====================================================');
      debugPrint('📄 [BOLETA PDF ANALYZER] INICIANDO ANÁLISIS DE PDF');
      debugPrint('📄 ARCHIVO: $fileName');
      debugPrint('====================================================');
      debugPrint('--- [PASO 1] TEXTO EXTRAÍDO DEL PDF (${lines.length} LÍNEAS) ---');
      for (int i = 0; i < lines.length; i++) {
        final line = lines[i].trim();
        if (line.isNotEmpty) {
          debugPrint('Línea [${(i + 1).toString().padLeft(2, '0')}]: $line');
        }
      }

      _accumulator.mergeRawPdfLines(lines);

      final boleta = _accumulator.buildModel();
      final validation = BoletaValidator.validate(boleta);

      debugPrint('====================================================');
      debugPrint('--- [PASO 2] MAPEADO DE LOS 6 CAMPOS OBJETIVO ---');
      debugPrint('1. 📅 FECHA BOLETA : ${boleta.encabezado.periodo.isNotEmpty ? boleta.encabezado.periodo : "NO DETECTADO"}');
      debugPrint('2. 🪪 DNI (8 DIG)   : ${boleta.persona.dni.isNotEmpty ? boleta.persona.dni : "NO DETECTADO"}');
      debugPrint('3. 🎁 ING. NO AFEC  : S/ ${boleta.ingresosNoAfectos.toStringAsFixed(2)}');
      debugPrint('4. 🏢 DESC. COOP    : S/ ${boleta.descuentosCooperativaCB.toStringAsFixed(2)}');
      debugPrint('5. 💵 TOT. INGRESOS : S/ ${boleta.totales.totalIngresos.toStringAsFixed(2)}');
      debugPrint('6. 📉 TOT. DESCUENTO: S/ ${boleta.totales.totalDescuentos.toStringAsFixed(2)}');

      debugPrint('--- DETALLE CONCEPTOS DE INGRESOS ---');
      if (boleta.ingresos.isEmpty) {
        debugPrint('  (No se registraron conceptos de ingresos)');
      } else {
        for (final ing in boleta.ingresos) {
          debugPrint('  [+ INGRESOS] ${ing.codigo} ${ing.concepto} -> S/ ${ing.monto.toStringAsFixed(2)}');
        }
      }

      debugPrint('--- DETALLE CONCEPTOS DE DESCUENTOS ---');
      if (boleta.descuentos.isEmpty) {
        debugPrint('  (No se registraron conceptos de descuentos)');
      } else {
        for (final desc in boleta.descuentos) {
          final isCoopCB = RegExp(r'\bMULTIPLESCB\b').hasMatch(desc.concepto.toUpperCase()) ||
                           RegExp(r'\bCOOPMULT\b').hasMatch(desc.concepto.toUpperCase());
          final statusTag = isCoopCB
              ? '✅ SE INCLUYE EN DESC. COOP'
              : '❌ IGNORADO PARA DESC. COOP (OTRO CONCEPTO)';
          debugPrint('  [- DESCUENTO] ${desc.concepto} -> S/ ${desc.monto.toStringAsFixed(2)} [$statusTag]');
        }
      }

      debugPrint('====================================================');
      debugPrint('📊 RESULTADO DE VALIDACIÓN:');
      debugPrint('   - Estado: ${validation.isValid ? "✅ VÁLIDO (100%)" : "⚠️ INCOMPLETO"}');
      if (validation.errors.isNotEmpty) {
        debugPrint('   - Observaciones/Faltantes: ${validation.errors.join(", ")}');
      }
      debugPrint('====================================================');

      if (!mounted) return;

      setState(() {
        _isProcessing = false;
        _extractedBoleta = boleta;
        _validationResult = validation;
      });
    } catch (e) {
      if (mounted) {
        setState(() => _isProcessing = false);
        _showErrorSnackBar('Error al procesar el archivo PDF: $e');
      }
    }
  }

  /// Construye un RecognizedText sintético para el Zone Mapper a partir del texto del PDF
  RecognizedText _buildFakeRecognizedTextFromLines(List<String> rawLines) {
    final blocks = <TextBlock>[];
    final lines = BoletaNormalizer.normalizeLines(rawLines);

    // Crear bloques virtuales ordenados de arriba a abajo
    double currentY = 50.0;
    for (final lineText in lines) {
      final textLine = TextLine(
        text: lineText,
        elements: const [],
        boundingBox: Rect.fromLTWH(100, currentY, 600, 20),
        recognizedLanguages: const ['es'],
        cornerPoints: const [],
        angle: 0.0,
        confidence: 1.0,
      );

      final block = TextBlock(
        text: lineText,
        lines: [textLine],
        boundingBox: Rect.fromLTWH(100, currentY, 600, 20),
        recognizedLanguages: const ['es'],
        cornerPoints: const [],
      );

      blocks.add(block);
      currentY += 25.0;
    }

    return RecognizedText(text: lines.join('\n'), blocks: blocks);
  }

  void _showErrorSnackBar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.redAccent),
    );
  }

  void _confirmAndUse() {
    if (_extractedBoleta == null) return;
    ref.read(boletaScaneadaProvider.notifier).set(_extractedBoleta!);
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('✅ Datos de boleta cargados en la evaluación.'),
        backgroundColor: Colors.teal,
        duration: Duration(seconds: 4),
      ),
    );
  }

  void _showDetailedReview() {
    if (_extractedBoleta == null || _validationResult == null) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BoletaReviewSheet(
        boleta: _extractedBoleta!,
        validation: _validationResult!,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // UI Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1420),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F1420),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Importar Boleta PDF',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Zona de Carga / Drag Box ────────────────────────────────────
            _buildUploadDropZone(),
            const SizedBox(height: 20),

            // ── Carga en Progreso ─────────────────────────────────────────
            if (_isProcessing) ...[
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A2235),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFF1691D5).withValues(alpha: 0.3)),
                ),
                child: const Column(
                  children: [
                    CircularProgressIndicator(color: Color(0xFF1691D5)),
                    SizedBox(height: 16),
                    Text(
                      'Extrayendo datos de la boleta PDF…',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Mapeando DNI, Período, Ingresos No Afectos y Descuentos',
                      style: TextStyle(color: Colors.white54, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],

            // ── Resultados de la Extracción ──────────────────────────────
            if (!_isProcessing && _extractedBoleta != null) ...[
              _buildExtractedDataSummaryCard(),
              const SizedBox(height: 20),
              _buildActionButtons(),
            ],
          ],
        ),
      ),
    );
  }

  // ── Caja para Seleccionar PDF/Imagen ────────────────────────────────────
  Widget _buildUploadDropZone() {
    return GestureDetector(
      onTap: _isProcessing ? null : _pickAndProcessFile,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
        decoration: BoxDecoration(
          color: const Color(0xFF1A2235),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFF1691D5).withValues(alpha: 0.6),
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1691D5).withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.picture_as_pdf_rounded,
                color: Color(0xFF1691D5),
                size: 40,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _selectedFileName ?? 'Toca para seleccionar archivo de Boleta (.pdf)',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Formatos permitidos: únicamente boletas electrónicas en PDF (.pdf)',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white54, fontSize: 12),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1691D5),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: _isProcessing ? null : _pickAndProcessFile,
              icon: const Icon(Icons.picture_as_pdf_rounded, size: 20),
              label: Text(_selectedFileName == null ? 'Buscar PDF' : 'Cambiar PDF'),
            ),
          ],
        ),
      ),
    );
  }

  // ── Resumen de los 6 Campos Clave Extraídos ──────────────────────────────
  Widget _buildExtractedDataSummaryCard() {
    final b = _extractedBoleta!;
    final pct = _accumulator.progressPercent;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A2235),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.teal.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.check_circle_rounded, color: Colors.teal, size: 20),
                  SizedBox(width: 8),
                  Text(
                    '6 Campos Clave Procesados',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.teal.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.teal),
                ),
                child: Text(
                  '$pct%',
                  style: const TextStyle(
                    color: Colors.tealAccent,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const Divider(color: Colors.white10, height: 24),

          // 1. Fecha Boleta
          _fieldRow(
            icon: Icons.calendar_today_rounded,
            label: '1. Fecha Boleta',
            value: b.encabezado.periodo.isNotEmpty ? b.encabezado.periodo : 'No detectado',
            ok: b.encabezado.periodo.isNotEmpty,
          ),
          const SizedBox(height: 10),

          // 2. DNI
          _fieldRow(
            icon: Icons.badge_rounded,
            label: '2. DNI Titular',
            value: b.persona.dni.isNotEmpty ? b.persona.dni : 'No detectado',
            ok: RegExp(r'^\d{8}$').hasMatch(b.persona.dni),
          ),
          const SizedBox(height: 10),

          // 3. Ingresos No Afectos
          _fieldRow(
            icon: Icons.card_giftcard_rounded,
            label: '3. Ingresos No Afectos (Bonif/Aguinaldo)',
            value: 'S/ ${b.ingresosNoAfectos.toStringAsFixed(2)}',
            ok: true,
          ),
          const SizedBox(height: 10),

          // 4. Descuentos Cooperativa
          _fieldRow(
            icon: Icons.account_balance_rounded,
            label: '4. Descuentos Coop (MULTIPLESCB / COOPMULT)',
            value: 'S/ ${b.descuentosCooperativaCB.toStringAsFixed(2)}',
            ok: true,
          ),
          const SizedBox(height: 10),

          // 5. Total Ingresos
          _fieldRow(
            icon: Icons.arrow_upward_rounded,
            label: '5. Total Ingresos',
            value: 'S/ ${b.totales.totalIngresos.toStringAsFixed(2)}',
            ok: b.totales.totalIngresos > 0,
          ),
          const SizedBox(height: 10),

          // 6. Total Descuentos
          _fieldRow(
            icon: Icons.arrow_downward_rounded,
            label: '6. Total Descuentos',
            value: 'S/ ${b.totales.totalDescuentos.toStringAsFixed(2)}',
            ok: b.totales.totalDescuentos >= 0,
          ),
        ],
      ),
    );
  }

  Widget _fieldRow({
    required IconData icon,
    required String label,
    required String value,
    required bool ok,
  }) {
    return Row(
      children: [
        Icon(icon, size: 16, color: ok ? Colors.tealAccent : Colors.white38),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: ok ? Colors.white : Colors.amber,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.teal,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(50),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          icon: const Icon(Icons.analytics_rounded),
          label: const Text(
            'Usar en Evaluación de Liquidez',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          onPressed: _confirmAndUse,
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.white70,
            side: const BorderSide(color: Colors.white24),
            minimumSize: const Size.fromHeight(46),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          icon: const Icon(Icons.visibility_rounded, size: 18),
          label: const Text('Ver desglose completo'),
          onPressed: _showDetailedReview,
        ),
      ],
    );
  }
}

import 'dart:io';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart' as pdf;

import '../data/boleta_field_accumulator.dart';
import '../data/boleta_validator.dart';
import '../domain/boleta_model.dart';
import '../providers/boleta_providers.dart';
import '../providers/boleta_qr_provider.dart';
import 'boleta_review_sheet.dart';

/// Pantalla para subir e importar Boletas de Pago MINEDU EXCLUSIVAMENTE en formato PDF.
class BoletaUploadScreen extends ConsumerStatefulWidget {
  const BoletaUploadScreen({super.key, this.initialFilePath, this.initialFileName});

  /// PDF recibido desde "Compartir" de otra app: se procesa al abrir la pantalla.
  final String? initialFilePath;
  final String? initialFileName;

  @override
  ConsumerState<BoletaUploadScreen> createState() => _BoletaUploadScreenState();
}

class _BoletaUploadScreenState extends ConsumerState<BoletaUploadScreen> {
  bool _isProcessing = false;
  String? _selectedFileName;
  BoletaModel? _extractedBoleta;
  BoletaValidationResult? _validationResult;
  final BoletaFieldAccumulator _accumulator = BoletaFieldAccumulator();

  @override
  void initState() {
    super.initState();
    final path = widget.initialFilePath;
    if (path != null) {
      final name = widget.initialFileName ?? path.split(RegExp(r'[\\/]')).last;
      WidgetsBinding.instance.addPostFrameCallback((_) => _processPdf(path, name));
    }
  }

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

      final fileName = file.name;
      if (!fileName.toLowerCase().endsWith('.pdf')) {
        _showErrorSnackBar('Únicamente se permiten archivos en formato PDF (.pdf).');
        return;
      }
      await _processPdf(file.path, fileName);
    } catch (e) {
      if (mounted) _showErrorSnackBar('Error al abrir el archivo: $e');
    }
  }

  /// Extrae y valida los datos de una boleta PDF (elegida aquí o compartida desde otra app).
  Future<void> _processPdf(String filePath, String fileName) async {
    if (!mounted) return;
    try {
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

  void _showErrorSnackBar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.redAccent),
    );
  }

  Future<void> _confirmAndUse() async {
    if (_extractedBoleta == null) return;
    
    final datos = _extractedBoleta!.toBoletaDatos();
    if (datos.esAntigua && mounted) {
      final bool? continuar = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          backgroundColor: Theme.of(context).cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: Colors.amber.withValues(alpha: 0.3)),
          ),
          title: Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: Colors.amber, size: 28),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Alerta: Boleta Antigua',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'La boleta PDF obtenida corresponde al periodo "${_extractedBoleta!.encabezado.periodo}", la cual tiene 2 meses o más de antigüedad.',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.8),
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.amber.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.amber.withValues(alpha: 0.3)),
                ),
                child: const Text(
                  '⚠️ Se recomienda solicitar al docente la boleta del mes actual o anterior para una evaluación válida.',
                  style: TextStyle(
                    color: Colors.amber,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(
                'Cancelar',
                style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6)),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber,
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text(
                'Usar de todos modos',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      );
      if (continuar != true) return;
    }

    ref.read(boletaScaneadaProvider.notifier).set(_extractedBoleta!);
    ref.read(boletaQrProvider.notifier).setBoleta(datos);
    if (mounted) {
      Navigator.of(context).pop(true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Datos de boleta cargados en la evaluación.'),
          backgroundColor: Colors.teal,
          duration: Duration(seconds: 4),
        ),
      );
    }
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = const Color(0xFF1691D5);
    final onSurface = Theme.of(context).colorScheme.onSurface;
    final subtextColor = onSurface.withValues(alpha: 0.65);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        foregroundColor: onSurface,
        elevation: 0,
        title: Text(
          'Importar Boleta PDF',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: onSurface),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Zona de Carga / Drag Box ────────────────────────────────────
            _buildUploadDropZone(context, isDark, primaryColor, onSurface, subtextColor),
            const SizedBox(height: 20),

            // ── Carga en Progreso ─────────────────────────────────────────
            if (_isProcessing) ...[
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: primaryColor.withValues(alpha: 0.3)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    CircularProgressIndicator(color: primaryColor, strokeWidth: 3),
                    const SizedBox(height: 16),
                    Text(
                      'Extrayendo datos de la boleta PDF…',
                      style: TextStyle(color: onSurface, fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Mapeando DNI, Período, Ingresos No Afectos y Descuentos',
                      style: TextStyle(color: subtextColor, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],

            // ── Resultados de la Extracción ──────────────────────────────
            if (!_isProcessing && _extractedBoleta != null) ...[
              _buildExtractedDataSummaryCard(context, isDark, primaryColor, onSurface, subtextColor),
              const SizedBox(height: 20),
              _buildActionButtons(context, onSurface, subtextColor),
            ],
          ],
        ),
      ),
    );
  }

  // ── Caja para Seleccionar PDF ────────────────────────────────────────────
  Widget _buildUploadDropZone(
    BuildContext context,
    bool isDark,
    Color primaryColor,
    Color onSurface,
    Color subtextColor,
  ) {
    return GestureDetector(
      onTap: _isProcessing ? null : _pickAndProcessFile,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
        decoration: BoxDecoration(
          color: isDark
              ? Theme.of(context).cardColor
              : Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: primaryColor.withValues(alpha: isDark ? 0.6 : 0.5),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: primaryColor.withValues(alpha: isDark ? 0.08 : 0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: primaryColor.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.picture_as_pdf_rounded,
                color: primaryColor,
                size: 42,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _selectedFileName ?? 'Toca para seleccionar archivo de Boleta (.pdf)',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: onSurface,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Formatos permitidos: únicamente boletas electrónicas en PDF (.pdf)',
              textAlign: TextAlign.center,
              style: TextStyle(color: subtextColor, fontSize: 12),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 13),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
              onPressed: _isProcessing ? null : _pickAndProcessFile,
              icon: const Icon(Icons.folder_open_rounded, size: 18),
              label: Text(
                _selectedFileName == null ? 'Buscar PDF' : 'Cambiar PDF',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Resumen de los 6 Campos Clave Extraídos ──────────────────────────────
  Widget _buildExtractedDataSummaryCard(
    BuildContext context,
    bool isDark,
    Color primaryColor,
    Color onSurface,
    Color subtextColor,
  ) {
    final b = _extractedBoleta!;
    final pct = _accumulator.progressPercent;
    final tealColor = isDark ? const Color(0xFF14B8A6) : const Color(0xFF0D9488);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: tealColor.withValues(alpha: 0.5), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.check_circle_rounded, color: tealColor, size: 22),
                  const SizedBox(width: 8),
                  Text(
                    '6 Campos Clave Procesados',
                    style: TextStyle(
                      color: onSurface,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: tealColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: tealColor),
                ),
                child: Text(
                  '$pct%',
                  style: TextStyle(
                    color: tealColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          Divider(color: Theme.of(context).dividerColor, height: 24),

          // 1. Fecha Boleta
          _fieldRow(
            context,
            icon: Icons.calendar_today_rounded,
            label: '1. Fecha Boleta',
            value: b.encabezado.periodo.isNotEmpty ? b.encabezado.periodo : 'No detectado',
            ok: b.encabezado.periodo.isNotEmpty,
            onSurface: onSurface,
            subtextColor: subtextColor,
            tealColor: tealColor,
          ),
          const SizedBox(height: 10),

          // 2. DNI
          _fieldRow(
            context,
            icon: Icons.badge_rounded,
            label: '2. DNI Titular',
            value: b.persona.dni.isNotEmpty ? b.persona.dni : 'No detectado',
            ok: RegExp(r'^\d{8}$').hasMatch(b.persona.dni),
            onSurface: onSurface,
            subtextColor: subtextColor,
            tealColor: tealColor,
          ),
          const SizedBox(height: 10),

          // 3. Ingresos No Afectos
          _fieldRow(
            context,
            icon: Icons.card_giftcard_rounded,
            label: '3. Ingresos No Afectos (Bonif/Aguinaldo)',
            value: 'S/ ${b.ingresosNoAfectos.toStringAsFixed(2)}',
            ok: true,
            onSurface: onSurface,
            subtextColor: subtextColor,
            tealColor: tealColor,
          ),
          const SizedBox(height: 10),

          // 4. Descuentos Cooperativa
          _fieldRow(
            context,
            icon: Icons.account_balance_rounded,
            label: '4. Descuentos Coop (MULTIPLESCB / COOPMULT)',
            value: 'S/ ${b.descuentosCooperativaCB.toStringAsFixed(2)}',
            ok: true,
            onSurface: onSurface,
            subtextColor: subtextColor,
            tealColor: tealColor,
          ),
          const SizedBox(height: 10),

          // 5. Total Ingresos
          _fieldRow(
            context,
            icon: Icons.arrow_upward_rounded,
            label: '5. Total Ingresos',
            value: 'S/ ${b.totales.totalIngresos.toStringAsFixed(2)}',
            ok: b.totales.totalIngresos > 0,
            onSurface: onSurface,
            subtextColor: subtextColor,
            tealColor: tealColor,
          ),
          const SizedBox(height: 10),

          // 6. Total Descuentos
          _fieldRow(
            context,
            icon: Icons.arrow_downward_rounded,
            label: '6. Total Descuentos',
            value: 'S/ ${b.totales.totalDescuentos.toStringAsFixed(2)}',
            ok: b.totales.totalDescuentos >= 0,
            onSurface: onSurface,
            subtextColor: subtextColor,
            tealColor: tealColor,
          ),
        ],
      ),
    );
  }

  Widget _fieldRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    required bool ok,
    required Color onSurface,
    required Color subtextColor,
    required Color tealColor,
  }) {
    return Row(
      children: [
        Icon(icon, size: 16, color: ok ? tealColor : Theme.of(context).dividerColor),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: TextStyle(color: subtextColor, fontSize: 13),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: ok ? onSurface : (Theme.of(context).brightness == Brightness.dark ? Colors.amberAccent : Colors.amber.shade800),
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(
    BuildContext context,
    Color onSurface,
    Color subtextColor,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tealColor = isDark ? const Color(0xFF14B8A6) : const Color(0xFF0D9488);

    return Column(
      children: [
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: tealColor,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(50),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            elevation: 0,
          ),
          icon: const Icon(Icons.analytics_rounded),
          label: const Text(
            'Usar',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          onPressed: _confirmAndUse,
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            foregroundColor: onSurface,
            side: BorderSide(color: Theme.of(context).dividerColor),
            minimumSize: const Size.fromHeight(46),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          icon: Icon(Icons.visibility_rounded, size: 18, color: onSurface),
          label: Text('Ver desglose completo', style: TextStyle(color: onSurface)),
          onPressed: _showDetailedReview,
        ),
      ],
    );
  }
}

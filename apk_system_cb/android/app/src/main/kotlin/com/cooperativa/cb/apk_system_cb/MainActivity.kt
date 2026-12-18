package com.cooperativa.cb.apk_system_cb

import android.content.ContentValues
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.Color
import android.graphics.pdf.PdfRenderer
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.Environment
import android.os.ParcelFileDescriptor
import android.provider.MediaStore
import android.provider.OpenableColumns
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

/**
 * Recibe imágenes y PDF compartidos desde otras apps ("Compartir" → Analisis CB).
 * El archivo se copia a la caché de la app y su ruta se entrega a Flutter por el canal `cb/share`:
 *  - `getInitialSharedFile`: archivo con el que se abrió la app (o null).
 *  - `onSharedFile` (Kotlin → Flutter): archivo compartido con la app ya abierta.
 */
class MainActivity : FlutterFragmentActivity() {
    private var channel: MethodChannel? = null
    private var pendingFile: Map<String, String>? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).also {
            it.setMethodCallHandler { call, result ->
                when (call.method) {
                    "getInitialSharedFile" -> {
                        result.success(pendingFile)
                        pendingFile = null
                    }
                    "renderPdfPages" -> {
                        val path = call.argument<String>("path")
                        val maxPages = call.argument<Int>("maxPages") ?: 3
                        if (path == null) {
                            result.error("ARG", "Falta la ruta del PDF", null)
                        } else {
                            // Se renderiza fuera del hilo principal para no congelar la app
                            Thread {
                                val main = Handler(Looper.getMainLooper())
                                try {
                                    val pages = renderPdfPages(File(path), maxPages)
                                    main.post { result.success(pages) }
                                } catch (e: Exception) {
                                    main.post { result.error("PDF", e.message ?: "No se pudo leer el PDF", null) }
                                }
                            }.start()
                        }
                    }
                    "saveToDownloads" -> {
                        val source = call.argument<String>("path")
                        val name = call.argument<String>("name")
                        val mime = call.argument<String>("mimeType") ?: "application/pdf"
                        if (source == null || name == null) {
                            result.error("ARG", "Faltan la ruta o el nombre del archivo", null)
                        } else {
                            try {
                                result.success(saveToDownloads(File(source), name, mime))
                            } catch (e: Exception) {
                                result.error("SAVE", e.message ?: "No se pudo guardar en Descargas", null)
                            }
                        }
                    }
                    else -> result.notImplemented()
                }
            }
        }
        pendingFile = extractSharedFile(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        val file = extractSharedFile(intent) ?: return
        val ch = channel
        if (ch != null) ch.invokeMethod("onSharedFile", file) else pendingFile = file
    }

    private fun extractSharedFile(intent: Intent?): Map<String, String>? {
        if (intent == null) return null
        val uri: Uri? = when (intent.action) {
            Intent.ACTION_SEND -> streamUri(intent)
            Intent.ACTION_VIEW -> intent.data
            else -> null
        }
        if (uri == null) return null
        // Se marca como consumido para no reprocesarlo al recrear la actividad (p. ej. al girar)
        intent.action = Intent.ACTION_MAIN
        return try {
            val mime = intent.type ?: contentResolver.getType(uri) ?: ""
            val name = sanitize(displayName(uri) ?: "compartido")
            val ext = when {
                name.contains('.') -> ""
                mime == "application/pdf" -> ".pdf"
                mime.startsWith("image/") -> "." + mime.substringAfter('/').substringBefore(';')
                else -> ""
            }
            val dir = File(cacheDir, "compartidos").apply { mkdirs() }
            // Limpia lo compartido antes para no acumular archivos en la caché
            dir.listFiles()?.forEach { it.delete() }
            val out = File(dir, "${System.currentTimeMillis()}_$name$ext")
            contentResolver.openInputStream(uri)?.use { input ->
                out.outputStream().use { output -> input.copyTo(output) }
            } ?: return null
            mapOf("path" to out.absolutePath, "name" to "$name$ext", "mimeType" to mime)
        } catch (e: Exception) {
            null
        }
    }

    /**
     * Convierte las primeras páginas del PDF en imágenes PNG (fondo blanco, ~2000 px de ancho)
     * para buscar en ellas el código QR de la boleta. Devuelve las rutas de las imágenes.
     */
    private fun renderPdfPages(pdf: File, maxPages: Int): List<String> {
        val outDir = File(cacheDir, "pdf_paginas").apply { mkdirs() }
        outDir.listFiles()?.forEach { it.delete() }
        val rutas = mutableListOf<String>()
        ParcelFileDescriptor.open(pdf, ParcelFileDescriptor.MODE_READ_ONLY).use { fd ->
            PdfRenderer(fd).use { renderer ->
                val total = minOf(renderer.pageCount, maxPages)
                for (i in 0 until total) {
                    renderer.openPage(i).use { page ->
                        val escala = (2000f / page.width).coerceIn(1f, 4f)
                        val w = (page.width * escala).toInt()
                        val h = (page.height * escala).toInt()
                        val bmp = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888)
                        bmp.eraseColor(Color.WHITE)
                        page.render(bmp, null, null, PdfRenderer.Page.RENDER_MODE_FOR_DISPLAY)
                        val out = File(outDir, "pagina_${i + 1}_${System.currentTimeMillis()}.png")
                        out.outputStream().use { bmp.compress(Bitmap.CompressFormat.PNG, 100, it) }
                        bmp.recycle()
                        rutas.add(out.absolutePath)
                    }
                }
            }
        }
        return rutas
    }

    /**
     * Copia un archivo a la carpeta pública Descargas/BoletasCB (visible en "Archivos" y
     * en la app de descargas) sin abrirlo. Devuelve la ubicación legible para el usuario.
     */
    private fun saveToDownloads(source: File, name: String, mime: String): String {
        val carpeta = "BoletasCB"
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            val values = ContentValues().apply {
                put(MediaStore.Downloads.DISPLAY_NAME, name)
                put(MediaStore.Downloads.MIME_TYPE, mime)
                put(MediaStore.Downloads.RELATIVE_PATH, "${Environment.DIRECTORY_DOWNLOADS}/$carpeta")
                put(MediaStore.Downloads.IS_PENDING, 1)
            }
            val resolver = contentResolver
            val uri = resolver.insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, values)
                ?: throw IllegalStateException("No se pudo crear el archivo en Descargas")
            try {
                resolver.openOutputStream(uri)?.use { out -> source.inputStream().use { it.copyTo(out) } }
                    ?: throw IllegalStateException("No se pudo escribir en Descargas")
                values.clear()
                values.put(MediaStore.Downloads.IS_PENDING, 0)
                resolver.update(uri, values, null, null)
            } catch (e: Exception) {
                resolver.delete(uri, null, null)
                throw e
            }
            return "Descargas/$carpeta/$name"
        }
        // Android 9 o anterior: carpeta de descargas propia de la app (no requiere permisos)
        val dir = File(getExternalFilesDir(Environment.DIRECTORY_DOWNLOADS) ?: filesDir, carpeta).apply { mkdirs() }
        val out = File(dir, name)
        source.copyTo(out, overwrite = true)
        return out.absolutePath
    }

    @Suppress("DEPRECATION")
    private fun streamUri(intent: Intent): Uri? =
        if (Build.VERSION.SDK_INT >= 33) intent.getParcelableExtra(Intent.EXTRA_STREAM, Uri::class.java)
        else intent.getParcelableExtra(Intent.EXTRA_STREAM) as? Uri

    private fun displayName(uri: Uri): String? {
        if (uri.scheme == "file") return uri.lastPathSegment
        return try {
            contentResolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)?.use { c ->
                if (c.moveToFirst()) c.getString(0) else null
            }
        } catch (e: Exception) {
            null
        }
    }

    private fun sanitize(name: String): String =
        name.replace(Regex("[^A-Za-z0-9._-]"), "_").take(80)

    companion object {
        private const val CHANNEL = "cb/share"
    }
}

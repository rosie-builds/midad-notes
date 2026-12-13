package com.mohamednitro.midad

import android.graphics.Bitmap
import android.graphics.Color
import android.graphics.pdf.PdfRenderer
import android.os.ParcelFileDescriptor
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream

/**
 * Midad uses the platform PDF renderer to turn imported PDF pages into page
 * backgrounds. No third-party PDF library, no network.
 */
class MainActivity : FlutterActivity() {
    private val channelName = "midad/pdf"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                try {
                    when (call.method) {
                        "pageCount" -> {
                            val path = call.argument<String>("path")
                            if (path == null) {
                                result.error("bad_args", "path is required", null)
                            } else {
                                result.success(pageCount(path))
                            }
                        }
                        "renderPage" -> {
                            val path = call.argument<String>("path")
                            val index = call.argument<Int>("index")
                            val out = call.argument<String>("out")
                            val width = call.argument<Int>("width") ?: 1400
                            if (path == null || index == null || out == null) {
                                result.error("bad_args", "path, index and out are required", null)
                            } else {
                                renderPage(path, index, out, width)
                                result.success(out)
                            }
                        }
                        else -> result.notImplemented()
                    }
                } catch (error: Exception) {
                    result.error("pdf_error", error.message ?: "pdf error", null)
                }
            }
    }

    private fun openRenderer(path: String): PdfRenderer {
        val file = File(path)
        if (!file.exists()) throw IllegalArgumentException("missing file: $path")
        val descriptor = ParcelFileDescriptor.open(file, ParcelFileDescriptor.MODE_READ_ONLY)
        return PdfRenderer(descriptor)
    }

    private fun pageCount(path: String): Int {
        val renderer = openRenderer(path)
        try {
            return renderer.pageCount
        } finally {
            renderer.close()
        }
    }

    private fun renderPage(path: String, index: Int, out: String, targetWidth: Int) {
        val renderer = openRenderer(path)
        try {
            if (index < 0 || index >= renderer.pageCount) {
                throw IllegalArgumentException("page $index out of range")
            }
            val page = renderer.openPage(index)
            try {
                val scale = targetWidth.toFloat() / page.width.toFloat()
                val width = targetWidth
                val height = Math.max(1, Math.round(page.height * scale))
                val bitmap = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
                bitmap.eraseColor(Color.WHITE)
                page.render(bitmap, null, null, PdfRenderer.Page.RENDER_MODE_FOR_DISPLAY)
                val file = File(out)
                file.parentFile?.mkdirs()
                FileOutputStream(file).use { stream ->
                    bitmap.compress(Bitmap.CompressFormat.PNG, 100, stream)
                }
                bitmap.recycle()
            } finally {
                page.close()
            }
        } finally {
            renderer.close()
        }
    }
}

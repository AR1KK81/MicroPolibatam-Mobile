package id.ac.polibatam.micro.micropolibatam_mobile

import android.content.ContentValues
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import android.widget.Toast
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.nio.charset.StandardCharsets

class MainActivity : FlutterActivity() {
    private val channelName = "id.ac.polibatam.micro/files"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "openUrl" -> {
                        val url = call.argument<String>("url")
                        if (url.isNullOrBlank()) {
                            result.error("INVALID_URL", "URL kosong.", null)
                            return@setMethodCallHandler
                        }
                        try {
                            val intent = Intent(Intent.ACTION_VIEW, Uri.parse(url)).apply {
                                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            }
                            startActivity(intent)
                            result.success(true)
                        } catch (e: Exception) {
                            Toast.makeText(
                                this,
                                "Tidak ada aplikasi untuk membuka tautan ini.",
                                Toast.LENGTH_SHORT
                            ).show()
                            result.error("OPEN_FAILED", e.message, null)
                        }
                    }

                    "saveFile" -> {
                        val fileName = call.argument<String>("fileName") ?: "dokumen.txt"
                        val content = call.argument<String>("content") ?: ""
                        val mimeType = call.argument<String>("mimeType") ?: "text/plain"
                        val bytes = content.toByteArray(StandardCharsets.UTF_8)

                        try {
                            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                                val values = ContentValues().apply {
                                    put(MediaStore.Downloads.DISPLAY_NAME, fileName)
                                    put(MediaStore.Downloads.MIME_TYPE, mimeType)
                                    put(MediaStore.Downloads.RELATIVE_PATH, Environment.DIRECTORY_DOWNLOADS)
                                    put(MediaStore.Downloads.IS_PENDING, 1)
                                }
                                val uri = contentResolver.insert(
                                    MediaStore.Downloads.EXTERNAL_CONTENT_URI,
                                    values
                                ) ?: throw IllegalStateException("Gagal membuat file di Downloads.")

                                contentResolver.openOutputStream(uri)?.use { stream ->
                                    stream.write(bytes)
                                }
                                values.clear()
                                values.put(MediaStore.Downloads.IS_PENDING, 0)
                                contentResolver.update(uri, values, null, null)

                                Toast.makeText(
                                    this,
                                    "Tersimpan di folder Download: $fileName",
                                    Toast.LENGTH_LONG
                                ).show()

                                try {
                                    val viewIntent = Intent(Intent.ACTION_VIEW).apply {
                                        setDataAndType(uri, mimeType)
                                        addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                                        addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                                    }
                                    startActivity(viewIntent)
                                } catch (_: Exception) {
                                    // Jika belum ada aplikasi penampil (mis. CSV), file tetap tersimpan di Download.
                                }
                                result.success(uri.toString())
                            } else {
                                val dir = getExternalFilesDir(Environment.DIRECTORY_DOWNLOADS)
                                    ?: filesDir
                                val outFile = File(dir, fileName)
                                outFile.writeBytes(bytes)
                                Toast.makeText(
                                    this,
                                    "Tersimpan: ${outFile.absolutePath}",
                                    Toast.LENGTH_LONG
                                ).show()
                                result.success(outFile.absolutePath)
                            }
                        } catch (e: Exception) {
                            Toast.makeText(
                                this,
                                "Gagal menyimpan file: ${e.message}",
                                Toast.LENGTH_SHORT
                            ).show()
                            result.error("SAVE_FAILED", e.message, null)
                        }
                    }

                    else -> result.notImplemented()
                }
            }
    }
}

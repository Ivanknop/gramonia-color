package com.coloresdegramonia.colores_de_gramonia

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.ContentValues
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    // Android 9 o menos: lo que espera a que se elija dónde guardar el PNG.
    private var pendiente: Pair<ByteArray, MethodChannel.Result>? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val mensajero = flutterEngine.dartExecutor.binaryMessenger
        // Abre enlaces (el blog de los cuentos) en el navegador, sin sumar
        // dependencias: lo usa lib/ui/enlaces.dart.
        MethodChannel(mensajero, "gramonia/enlaces").setMethodCallHandler { llamada, resultado ->
            if (llamada.method != "abrir") {
                resultado.notImplemented()
                return@setMethodCallHandler
            }
            val url = llamada.argument<String>("url")
            if (url == null || !(url.startsWith("https://") || url.startsWith("http://"))) {
                resultado.success(false)
                return@setMethodCallHandler
            }
            try {
                startActivity(
                    Intent(Intent.ACTION_VIEW, Uri.parse(url))
                        .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                )
                resultado.success(true)
            } catch (e: ActivityNotFoundException) {
                resultado.success(false)
            }
        }
        // Guarda obras terminadas como PNG, sin permisos: lo usa lib/ui/galeria.dart.
        MethodChannel(mensajero, "gramonia/galeria").setMethodCallHandler { llamada, resultado ->
            when (llamada.method) {
                "guardar" -> {
                    val bytes = llamada.argument<ByteArray>("bytes")
                    val nombre = llamada.argument<String>("nombre")
                    val carpeta = llamada.argument<String>("carpeta")
                    if (bytes == null || nombre == null || carpeta == null) {
                        resultado.error("argumentos", "Faltan datos", null)
                    } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                        guardarEnGaleria(bytes, nombre, carpeta, resultado)
                    } else {
                        elegirDondeGuardar(bytes, nombre, resultado)
                    }
                }
                "usarComo" -> resultado.success(
                    usarComo(llamada.argument<String>("uri"), llamada.argument<String>("titulo"))
                )
                else -> resultado.notImplemented()
            }
        }
    }

    // Android 10 o más: MediaStore en Pictures/<carpeta>, sin permisos. Si el nombre ya
    // existe, MediaStore lo numera.
    private fun guardarEnGaleria(
        bytes: ByteArray,
        nombre: String,
        carpeta: String,
        resultado: MethodChannel.Result,
    ) {
        Thread {
            val resolver = contentResolver
            var uri: Uri? = null
            try {
                val datos = ContentValues().apply {
                    put(MediaStore.Images.Media.DISPLAY_NAME, nombre)
                    put(MediaStore.Images.Media.MIME_TYPE, "image/png")
                    put(
                        MediaStore.Images.Media.RELATIVE_PATH,
                        "${Environment.DIRECTORY_PICTURES}/$carpeta"
                    )
                    put(MediaStore.Images.Media.IS_PENDING, 1)
                }
                uri = resolver.insert(
                    MediaStore.Images.Media.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY),
                    datos
                ) ?: throw IllegalStateException("MediaStore no creó el archivo")
                resolver.openOutputStream(uri)!!.use { it.write(bytes) }
                resolver.update(
                    uri,
                    ContentValues().apply { put(MediaStore.Images.Media.IS_PENDING, 0) },
                    null,
                    null
                )
                val listo = mapOf("uri" to uri.toString(), "enGaleria" to true)
                runOnUiThread { resultado.success(listo) }
            } catch (e: Exception) {
                uri?.let { resolver.delete(it, null, null) }
                runOnUiThread { resultado.error("guardar", e.message, null) }
            }
        }.start()
    }

    // Android 9 o menos: quien juega elige dónde guardarlo (sin WRITE_EXTERNAL_STORAGE).
    private fun elegirDondeGuardar(bytes: ByteArray, nombre: String, resultado: MethodChannel.Result) {
        pendiente?.let { (_, anterior) -> anterior.success(null) }
        pendiente = bytes to resultado
        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType("image/png")
            .putExtra(Intent.EXTRA_TITLE, nombre)
        try {
            startActivityForResult(intent, PEDIDO_CREAR)
        } catch (e: ActivityNotFoundException) {
            pendiente = null
            resultado.error("guardar", "No hay dónde elegir", null)
        }
    }

    // Si Android cierra la Activity con el selector abierto, el guardado cuenta como cancelado.
    override fun onDestroy() {
        pendiente?.let { (_, resultado) -> runCatching { resultado.success(null) } }
        pendiente = null
        super.onDestroy()
    }

    @Deprecated("startActivityForResult, para no sumar dependencias de AndroidX")
    override fun onActivityResult(pedido: Int, codigo: Int, datos: Intent?) {
        super.onActivityResult(pedido, codigo, datos)
        if (pedido != PEDIDO_CREAR) return
        val (bytes, resultado) = pendiente ?: return
        pendiente = null
        val uri = datos?.data
        if (codigo != Activity.RESULT_OK || uri == null) {
            resultado.success(null)
            return
        }
        Thread {
            try {
                contentResolver.openOutputStream(uri)!!.use { it.write(bytes) }
                val listo = mapOf("uri" to uri.toString(), "enGaleria" to false)
                runOnUiThread { resultado.success(listo) }
            } catch (e: Exception) {
                runOnUiThread { resultado.error("guardar", e.message, null) }
            }
        }.start()
    }

    // El selector del sistema "Usar como": así no hace falta SET_WALLPAPER.
    private fun usarComo(uri: String?, titulo: String?): Boolean {
        if (uri == null || !uri.startsWith("content://")) return false
        val intent = Intent(Intent.ACTION_ATTACH_DATA)
            .setDataAndType(Uri.parse(uri), "image/png")
            .putExtra("mimeType", "image/png")
            .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        return try {
            startActivity(Intent.createChooser(intent, titulo))
            true
        } catch (e: ActivityNotFoundException) {
            false
        }
    }

    private companion object {
        const val PEDIDO_CREAR = 4071
    }
}

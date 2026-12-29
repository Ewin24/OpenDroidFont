package dev.opendroidfont

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.ContentValues
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.os.Handler
import android.os.Looper
import android.provider.MediaStore
import android.provider.OpenableColumns
import java.io.File
import java.io.IOException
import java.util.concurrent.Executors

private const val PICK_FONT = 4101
private val THEME_PACKAGES = listOf("com.android.thememanager", "com.miui.themestore")

class AndroidNativeApi(private val activity: Activity) : NativeApi {
    private val background = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())
    private var pendingPick: ((Result<PickedFile?>) -> Unit)? = null
    private var pickLimit = 0L

    fun close() {
        background.shutdown()
    }

    override fun getDeviceInfo(): DeviceInfo {
        val properties = systemProperties()
        fun property(vararg names: String) =
            names.firstNotNullOfOrNull { properties[it]?.takeIf(String::isNotBlank) }
        return DeviceInfo(
            manufacturer = Build.MANUFACTURER,
            brand = Build.BRAND,
            model = Build.MODEL,
            device = Build.DEVICE,
            androidVersion = Build.VERSION.RELEASE,
            sdkInt = Build.VERSION.SDK_INT.toLong(),
            securityPatch = Build.VERSION.SECURITY_PATCH,
            buildIncremental = Build.VERSION.INCREMENTAL,
            hyperOsVersion = property("ro.mi.os.version.name"),
            miuiVersion = property("ro.miui.ui.version.name"),
            region = property("ro.miui.region", "ro.mi.region"),
            themeManagerVersion = versionOf(THEME_PACKAGES[0]),
            themeStoreVersion = versionOf(THEME_PACKAGES[1]),
        )
    }

    override fun pickFontFile(maxBytes: Long, callback: (Result<PickedFile?>) -> Unit) {
        pendingPick?.invoke(Result.success(null))
        pendingPick = callback
        pickLimit = maxBytes
        // Font MIME types vary between file managers, so the parser decides.
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType("*/*")
        try {
            @Suppress("DEPRECATION")
            activity.startActivityForResult(intent, PICK_FONT)
        } catch (e: ActivityNotFoundException) {
            pendingPick = null
            callback(Result.failure(e))
        }
    }

    fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != PICK_FONT) return false
        val callback = pendingPick ?: return true
        pendingPick = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            callback(Result.success(null))
        } else {
            inBackground(callback) { copyToCache(uri, pickLimit) }
        }
        return true
    }

    override fun renderPreviews(
        fontPath: String,
        title: String,
        weights: List<Long>,
        variable: Boolean,
        callback: (Result<List<ByteArray>>) -> Unit,
    ) = inBackground(callback) {
        FontRenderer(File(fontPath), variable).previews(title, weights.map(Long::toInt))
    }

    override fun checkSystemFont(
        fontPath: String,
        variable: Boolean,
        callback: (Result<SystemFontCheck>) -> Unit,
    ) {
        // MIUI may swap the default typeface inside TextView, so ask one too.
        val textView = android.widget.TextView(activity).typeface
        inBackground(callback) {
            FontRenderer(File(fontPath), variable).compareWithSystem(textView)
        }
    }

    override fun saveToDownloads(
        sourcePath: String,
        displayName: String,
        callback: (Result<String>) -> Unit,
    ) = inBackground(callback) {
        // MediaStore.Downloads needs no permission but starts at Android 10,
        // which is older than any HyperOS release.
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
            throw FlutterError("unsupported_android", "Android 10 or later is required")
        }
        val resolver = activity.contentResolver
        val values = ContentValues().apply {
            put(MediaStore.Downloads.DISPLAY_NAME, displayName)
            put(MediaStore.Downloads.MIME_TYPE, "application/octet-stream")
            put(MediaStore.Downloads.RELATIVE_PATH, Environment.DIRECTORY_DOWNLOADS)
            put(MediaStore.Downloads.IS_PENDING, 1)
        }
        val uri = resolver.insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, values)
            ?: throw IOException("Downloads rejected the file")
        try {
            val output = resolver.openOutputStream(uri) ?: throw IOException("Cannot write $uri")
            output.use { out -> File(sourcePath).inputStream().use { it.copyTo(out) } }
            values.clear()
            values.put(MediaStore.Downloads.IS_PENDING, 0)
            resolver.update(uri, values, null, null)
        } catch (e: Exception) {
            resolver.delete(uri, null, null)
            throw e
        }
        uri.toString()
    }

    override fun openThemes(): Boolean = THEME_PACKAGES.any { name ->
        val intent = activity.packageManager.getLaunchIntentForPackage(name) ?: return@any false
        try {
            activity.startActivity(intent)
            true
        } catch (_: ActivityNotFoundException) {
            false
        } catch (_: SecurityException) {
            false
        }
    }

    private fun copyToCache(uri: Uri, maxBytes: Long): PickedFile {
        val resolver = activity.contentResolver
        val name = resolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)
            ?.use { if (it.moveToFirst()) it.getString(0) else null }
            ?: "font"
        // The name comes from another app: never use it as a path.
        val target = File(activity.cacheDir, "picked-font")
        val input = resolver.openInputStream(uri) ?: throw IOException("Cannot read $uri")
        input.use { source ->
            target.outputStream().use { out ->
                val buffer = ByteArray(64 * 1024)
                var total = 0L
                while (true) {
                    val read = source.read(buffer)
                    if (read < 0) break
                    total += read
                    if (total > maxBytes) throw FlutterError("too_large", "File over $maxBytes bytes")
                    out.write(buffer, 0, read)
                }
            }
        }
        return PickedFile(target.path, name)
    }

    private fun versionOf(packageName: String): String? = try {
        activity.packageManager.getPackageInfo(packageName, 0).versionName
    } catch (_: PackageManager.NameNotFoundException) {
        null
    }

    /** `getprop` is the public way to read ro.miui.* without hidden APIs. */
    private fun systemProperties(): Map<String, String> = try {
        val line = Regex("""^\[(.+?)]: \[(.*)]$""")
        ProcessBuilder("getprop").redirectErrorStream(true).start().inputStream
            .bufferedReader()
            .useLines { lines ->
                lines.mapNotNull(line::find).associate { it.groupValues[1] to it.groupValues[2] }
            }
    } catch (_: IOException) {
        emptyMap()
    }

    private fun <T> inBackground(callback: (Result<T>) -> Unit, work: () -> T) {
        background.execute {
            val result = runCatching(work)
            main.post { callback(result) }
        }
    }
}

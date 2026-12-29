package dev.opendroidfont

import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Typeface
import java.io.ByteArrayOutputStream
import java.io.File
import java.io.IOException
import java.nio.ByteBuffer
import java.security.MessageDigest

private const val WIDTH = 1080
private const val HEIGHT = 1920

// Themes crops about 100 px from each side of the preview cards.
private const val MARGIN = 140f
private const val SAMPLE = "Hamburgefonstiv ñáü¿¡ 0123456789"
private val SYSTEM_FONT_FILES = listOf(
    "/data/system/theme/fonts/Roboto-Regular.ttf",
    "/data/system/theme/fonts/MiSansVF.ttf",
)

class FontRenderer(private val file: File, private val variable: Boolean) {
    private val background = Color.rgb(244, 245, 241)
    private val ink = Color.rgb(17, 20, 19)
    private val muted = Color.rgb(90, 98, 94)

    private fun typeface(weight: Int): Typeface {
        val builder = Typeface.Builder(file)
        if (variable) builder.setFontVariationSettings("'wght' $weight")
        return builder.build() ?: throw IOException("Android cannot read this font")
    }

    fun previews(title: String, weights: List<Int>): List<ByteArray> {
        val regular = weights.minBy { kotlin.math.abs(it - 400) }
        val faces = (weights + regular).distinct().associateWith(::typeface)
        val face = faces.getValue(regular)
        val shown = if (weights.size <= 6) weights else
            List(6) { weights[it * (weights.size - 1) / 5] }
        return listOf(
            card { canvas ->
                line(canvas, title, 800f, 170f, faces.getValue(weights.last()))
                line(canvas, "Aa Ññ 123", 1040f, 120f, face, muted)
            },
            card { canvas ->
                shown.forEachIndexed { i, w ->
                    line(canvas, "$w  Hola, ¿qué tal?", 420f + i * 220f, 92f, faces.getValue(w))
                }
            },
            card { canvas ->
                listOf("ABCDEFGHIJKLM", "NÑOPQRSTUVWXYZ", "abcdefghijklm", "nñopqrstuvwxyz", "áéíóúü ¿? ¡!")
                    .forEachIndexed { i, text -> line(canvas, text, 480f + i * 230f, 100f, face) }
            },
            card { canvas ->
                line(canvas, "08:30", 700f, 280f, face)
                line(canvas, "0123456789", 980f, 110f, face)
                line(canvas, "$ 45.900 · 100 %", 1180f, 90f, face, muted)
            },
            encode(285, 74, Bitmap.CompressFormat.PNG) { canvas ->
                val paint = paint(face, 38f, ink)
                fit(paint, title, 253f)
                canvas.drawText(title, 16f, 50f, paint)
            },
        )
    }

    /**
     * Draws the same text with the chosen font and with each system typeface.
     * Everything goes through one Paint setup, so equal fonts give equal pixels.
     */
    fun compareWithSystem(textView: Typeface?): SystemFontCheck {
        val chosen = glyphs(typeface(400))
        val system = listOf(
            "default" to Typeface.DEFAULT,
            "sans-serif" to Typeface.create("sans-serif", Typeface.NORMAL),
            "textview" to (textView ?: Typeface.DEFAULT),
        )
        return SystemFontCheck(
            probes = system.map { (name, face) ->
                val drawn = glyphs(face)
                RenderProbe(name, similarity(chosen, drawn), fingerprint(drawn))
            },
            themeFontSha256 = SYSTEM_FONT_FILES.firstNotNullOfOrNull(::sha256OrNull),
        )
    }

    /** One bitmap per character, so a spacing difference cannot shift the rest. */
    private fun glyphs(face: Typeface): List<ByteArray> {
        val size = 128
        val paint = paint(face, 72f, Color.BLACK)
        val bitmap = Bitmap.createBitmap(size, size, Bitmap.Config.ALPHA_8)
        val canvas = Canvas(bitmap)
        return SAMPLE.filterNot(Char::isWhitespace).map { char ->
            bitmap.eraseColor(Color.TRANSPARENT)
            canvas.drawText(char.toString(), 24f, 92f, paint)
            ByteArray(bitmap.rowBytes * size).also {
                bitmap.copyPixelsToBuffer(ByteBuffer.wrap(it))
            }
        }
    }

    /** Mean overlap of ink per character. */
    private fun similarity(a: List<ByteArray>, b: List<ByteArray>): Double =
        a.zip(b).map { (x, y) ->
            var shared = 0L
            var total = 0L
            for (i in x.indices) {
                val p = x[i].toInt() and 0xFF
                val q = y[i].toInt() and 0xFF
                shared += minOf(p, q)
                total += maxOf(p, q)
            }
            if (total == 0L) 0.0 else shared.toDouble() / total
        }.average()

    private fun fingerprint(glyphs: List<ByteArray>): String {
        val digest = MessageDigest.getInstance("SHA-256")
        glyphs.forEach(digest::update)
        return hex(digest).take(12)
    }

    private fun sha256OrNull(path: String): String? = try {
        val digest = MessageDigest.getInstance("SHA-256")
        File(path).inputStream().use { input ->
            val buffer = ByteArray(64 * 1024)
            while (true) {
                val read = input.read(buffer)
                if (read < 0) break
                digest.update(buffer, 0, read)
            }
        }
        hex(digest)
    } catch (_: IOException) {
        null
    }

    private fun hex(digest: MessageDigest) =
        digest.digest().joinToString("") { "%02x".format(it) }

    private fun card(draw: (Canvas) -> Unit) =
        encode(WIDTH, HEIGHT, Bitmap.CompressFormat.JPEG, draw)

    private fun encode(
        width: Int,
        height: Int,
        format: Bitmap.CompressFormat,
        draw: (Canvas) -> Unit,
    ): ByteArray {
        val bitmap = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
        bitmap.eraseColor(background)
        draw(Canvas(bitmap))
        val output = ByteArrayOutputStream()
        bitmap.compress(format, 90, output)
        bitmap.recycle()
        return output.toByteArray()
    }

    private fun line(
        canvas: Canvas,
        text: String,
        y: Float,
        size: Float,
        face: Typeface,
        color: Int = ink,
    ) {
        val paint = paint(face, size, color).apply { textAlign = Paint.Align.CENTER }
        fit(paint, text, WIDTH - 2 * MARGIN)
        canvas.drawText(text, WIDTH / 2f, y, paint)
    }

    private fun fit(paint: Paint, text: String, maxWidth: Float) {
        val width = paint.measureText(text)
        if (width > maxWidth) paint.textSize *= maxWidth / width
    }

    private fun paint(face: Typeface, size: Float, color: Int) =
        Paint(Paint.ANTI_ALIAS_FLAG).apply {
            typeface = face
            textSize = size
            this.color = color
        }
}

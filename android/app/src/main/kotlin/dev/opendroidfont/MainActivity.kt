package dev.opendroidfont

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var api: AndroidNativeApi? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        api = AndroidNativeApi(this).also {
            NativeApi.setUp(flutterEngine.dartExecutor.binaryMessenger, it)
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        NativeApi.setUp(flutterEngine.dartExecutor.binaryMessenger, null)
        api?.close()
        api = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    @Deprecated("FlutterActivity is not a ComponentActivity")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (api?.onActivityResult(requestCode, resultCode, data) == true) return
        @Suppress("DEPRECATION")
        super.onActivityResult(requestCode, resultCode, data)
    }
}

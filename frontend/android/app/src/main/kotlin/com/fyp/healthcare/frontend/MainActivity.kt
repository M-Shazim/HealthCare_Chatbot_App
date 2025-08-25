// android/app/src/main/kotlin/com/fyp/healthcare/frontend/MainActivity.kt
package com.fyp.healthcare.frontend

import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import android.os.Environment

class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.fyp.healthcare.frontend/storage"

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler {
                call, result ->
            if (call.method == "getDownloadsPath") {
                val downloadsPath = getDownloadsPath()
                if (downloadsPath != null) {
                    result.success(downloadsPath)
                } else {
                    result.error("UNAVAILABLE", "Downloads path not available.", null)
                }
            } else {
                result.notImplemented()
            }
        }
    }

    private fun getDownloadsPath(): String? {
        val downloadsDir = Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS)
        return downloadsDir?.path
    }
}
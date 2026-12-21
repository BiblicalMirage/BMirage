package io.github.biblicalmirage.bmirage

import android.app.DownloadManager
import android.content.Context
import android.net.Uri
import android.os.Environment
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    // PDF downloads: hand the file to Android's DownloadManager, which saves it to
    // Downloads/BiblicalMirage, shows progress in the notification shade and opens it on tap.
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "bmirage/download").setMethodCallHandler { call, result ->
            if (call.method != "download") { result.notImplemented(); return@setMethodCallHandler }
            try {
                val url = call.argument<String>("url")!!
                val name = call.argument<String>("name")!!
                val req = DownloadManager.Request(Uri.parse(url))
                    .setTitle(call.argument<String>("title") ?: name)
                    .setMimeType("application/pdf")
                    .setNotificationVisibility(DownloadManager.Request.VISIBILITY_VISIBLE_NOTIFY_COMPLETED)
                    .setDestinationInExternalPublicDir(Environment.DIRECTORY_DOWNLOADS, "BiblicalMirage/$name")
                val dm = getSystemService(Context.DOWNLOAD_SERVICE) as DownloadManager
                result.success(dm.enqueue(req))
            } catch (e: Exception) {
                result.error("download", e.message, null)
            }
        }
    }
}

package io.github.biblicalmirage.bmirage

import android.app.DownloadManager
import android.content.Context
import android.content.Intent
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import android.net.Uri
import android.os.Bundle
import android.os.Environment
import android.speech.tts.TextToSpeech
import android.speech.tts.UtteranceProgressListener
import android.speech.tts.Voice
import java.io.File
import java.util.Locale
import java.util.concurrent.Executors
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var tts: TextToSpeech? = null
    private var ttsReady = false
    private var voice: MethodChannel? = null
    // 1080p video export: narration files being written, and the encoder (runs on its own thread)
    private val synthPending = HashMap<String, Pair<MethodChannel.Result, String>>()
    private val worker = Executors.newSingleThreadExecutor()
    private var maker: VideoMaker? = null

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
        // Narration for the animated videos: the phone's own text-to-speech voice in the reading language.
        // "speak" answers at once; "done" is sent back when the sentence has been read (or failed).
        voice = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "bmirage/voice").also { ch ->
            ch.setMethodCallHandler { call, result ->
                when (call.method) {
                    "speak" -> {
                        val text = call.argument<String>("text") ?: ""
                        val id = call.argument<String>("id") ?: "u"
                        val loc = Locale.forLanguageTag(call.argument<String>("lang") ?: "en-IN")
                        val rate = (call.argument<Double>("rate") ?: 1.0).toFloat()
                        withTts { t ->
                            val ok = t != null && t.isLanguageAvailable(loc) >= TextToSpeech.LANG_AVAILABLE
                            if (!ok) { result.success(false); return@withTts }
                            val v = bestVoice(t!!, loc)
                            if (v != null) t.voice = v else t.language = loc
                            t.setSpeechRate(rate)
                            t.setPitch(1.0f)
                            t.speak(text, TextToSpeech.QUEUE_FLUSH, Bundle(), id)
                            result.success(true)
                        }
                    }
                    "stop" -> { tts?.stop(); result.success(true) }
                    "has" -> {
                        val loc = Locale.forLanguageTag(call.argument<String>("lang") ?: "en-IN")
                        withTts { t -> result.success(t != null && t.isLanguageAvailable(loc) >= TextToSpeech.LANG_AVAILABLE) }
                    }
                    else -> result.notImplemented()
                }
            }
        }
        // Saving a topic video as a 1080p MP4: the app draws the frames, this side reads the
        // narration into WAV files and encodes everything with Android's own video encoder.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "bmirage/video").setMethodCallHandler { call, result ->
            when (call.method) {
                "synth" -> {
                    val loc = Locale.forLanguageTag(call.argument<String>("lang") ?: "en-IN")
                    val id = call.argument<String>("id") ?: "s"
                    val file = File(cacheDir, "narration_$id.wav")
                    withTts { t ->
                        if (t == null || t.isLanguageAvailable(loc) < TextToSpeech.LANG_AVAILABLE) { result.success(null); return@withTts }
                        val v = bestVoice(t, loc); if (v != null) t.voice = v else t.language = loc
                        t.setSpeechRate((call.argument<Double>("rate") ?: .95).toFloat())
                        synthPending[id] = result to file.absolutePath
                        if (t.synthesizeToFile(call.argument<String>("text") ?: "", Bundle(), file, id) != TextToSpeech.SUCCESS) {
                            synthPending.remove(id); result.success(null)
                        }
                    }
                }
                "begin" -> {
                    val segs = (call.argument<List<Map<String, Any>>>("segments") ?: emptyList()).map { (it["path"] as String) to (it["start"] as Number).toLong() }
                    val total = (call.argument<Number>("totalMs") ?: 0).toLong()
                    val w = call.argument<Int>("width") ?: 1080; val h = call.argument<Int>("height") ?: 1920; val fps = call.argument<Int>("fps") ?: 24
                    worker.execute {
                        try {
                            maker?.release()
                            maker = VideoMaker(this, w, h, fps, File(cacheDir, "export.mp4")).also { it.begin(segs, total) }
                            runOnUiThread { result.success(true) }
                        } catch (e: Exception) { runOnUiThread { result.error("video", e.message, null) } }
                    }
                }
                "frame" -> {
                    val px = call.argument<ByteArray>("rgba")!!
                    worker.execute {
                        try { maker!!.frame(px); runOnUiThread { result.success(true) } }
                        catch (e: Exception) { runOnUiThread { result.error("video", e.message, null) } }
                    }
                }
                "end" -> {
                    val name = call.argument<String>("name") ?: "BiblicalMirage.mp4"
                    worker.execute {
                        try {
                            val f = maker!!.end(); maker = null
                            val uri = VideoMaker.saveToGallery(this, f, name)
                            runOnUiThread { result.success(mapOf("uri" to uri, "path" to f.absolutePath)) }
                        } catch (e: Exception) { runOnUiThread { result.error("video", e.message, null) } }
                    }
                }
                "cancel" -> { worker.execute { maker?.release(); maker = null }; result.success(true) }
                "share" -> {
                    try {
                        val send = Intent(Intent.ACTION_SEND).apply {
                            type = "video/mp4"
                            putExtra(Intent.EXTRA_STREAM, Uri.parse(call.argument<String>("uri")))
                            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                        }
                        startActivity(Intent.createChooser(send, null)); result.success(true)
                    } catch (e: Exception) { result.error("share", e.message, null) }
                }
                else -> result.notImplemented()
            }
        }
        // Share text to any app (WhatsApp, Telegram, SMS, mail…) with Android's own share sheet.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "bmirage/share").setMethodCallHandler { call, result ->
            if (call.method != "share") { result.notImplemented(); return@setMethodCallHandler }
            try {
                val send = Intent(Intent.ACTION_SEND).apply {
                    type = "text/plain"
                    putExtra(Intent.EXTRA_TEXT, call.argument<String>("text") ?: "")
                }
                startActivity(Intent.createChooser(send, null))
                result.success(true)
            } catch (e: Exception) {
                result.error("share", e.message, null)
            }
        }
    }

    /// A sentence finished: either narration being read aloud, or a WAV file for a video.
    private fun finished(id: String?, ok: Boolean) {
        val pending = synthPending.remove(id)
        if (pending == null) { voice?.invokeMethod("done", id); return }
        val (result, path) = pending
        result.success(if (ok) mapOf("path" to path, "ms" to VideoMaker.wavMs(path)) else null)
    }

    private fun online(): Boolean {
        val cm = getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager
        val caps = cm.getNetworkCapabilities(cm.activeNetwork) ?: return false
        return caps.hasCapability(NetworkCapabilities.NET_CAPABILITY_VALIDATED)
    }

    /// The most natural installed voice for the language: Google's online (neural) voices
    /// when the phone is online, otherwise the best offline one.
    private fun bestVoice(t: TextToSpeech, loc: Locale): Voice? {
        val net = online()
        val all = try { t.voices } catch (e: Exception) { null } ?: return null
        val same = all.filter { it.locale.language == loc.language && !it.features.contains(TextToSpeech.Engine.KEY_FEATURE_NOT_INSTALLED) }
        val country = same.filter { it.locale.country.equals(loc.country, ignoreCase = true) }.ifEmpty { same }
        return country.filter { net || !it.isNetworkConnectionRequired }
            .maxByOrNull { it.quality * 10 + (if (it.isNetworkConnectionRequired) 6 else 0) - it.latency / 100 }
    }

    private val waiting = mutableListOf<(TextToSpeech?) -> Unit>()

    private fun withTts(job: (TextToSpeech?) -> Unit) {
        val t = tts
        if (t != null && ttsReady) { job(t); return }
        waiting.add(job)
        if (t != null) return
        tts = TextToSpeech(this) { status ->
            ttsReady = status == TextToSpeech.SUCCESS
            val engine = tts!!
            engine.setOnUtteranceProgressListener(object : UtteranceProgressListener() {
                override fun onStart(id: String?) {}
                override fun onDone(id: String?) { runOnUiThread { finished(id, true) } }
                @Deprecated("Deprecated in Java")
                override fun onError(id: String?) { runOnUiThread { finished(id, false) } }
            })
            val jobs = waiting.toList(); waiting.clear()
            runOnUiThread { jobs.forEach { it(if (ttsReady) engine else null) } }
        }
    }

    override fun onDestroy() {
        tts?.shutdown(); tts = null
        super.onDestroy()
    }
}

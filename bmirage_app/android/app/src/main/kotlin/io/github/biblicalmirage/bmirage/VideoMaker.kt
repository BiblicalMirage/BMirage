package io.github.biblicalmirage.bmirage

import android.content.ContentValues
import android.content.Context
import android.media.MediaCodec
import android.media.MediaCodecInfo
import android.media.MediaFormat
import android.media.MediaMuxer
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import java.io.File
import java.io.RandomAccessFile
import java.nio.ByteBuffer
import java.nio.ByteOrder

/**
 * Makes an MP4 (H.264 video + AAC audio) from frames drawn by the app and the narration
 * WAV files read by the phone's voice. Audio is mixed and encoded first (kept in memory),
 * then frames are encoded one by one as they arrive; both go into one MediaMuxer.
 */
class VideoMaker(private val ctx: Context, val width: Int, val height: Int, private val fps: Int, private val out: File) {
    private class Sample(val data: ByteArray, val timeUs: Long, val flags: Int)

    private var muxer: MediaMuxer? = null
    private var video: MediaCodec? = null
    private var videoTrack = -1
    private var audioTrack = -1
    private var audioFormat: MediaFormat? = null
    private val audioSamples = ArrayList<Sample>()
    private var started = false
    private var frames = 0L

    /** segments: list of (wav path, start ms). Silence between them. */
    fun begin(segments: List<Pair<String, Long>>, totalMs: Long) {
        encodeAudio(segments, totalMs)
        val f = MediaFormat.createVideoFormat(MediaFormat.MIMETYPE_VIDEO_AVC, width, height).apply {
            setInteger(MediaFormat.KEY_COLOR_FORMAT, MediaCodecInfo.CodecCapabilities.COLOR_FormatYUV420Flexible)
            setInteger(MediaFormat.KEY_BIT_RATE, 4_000_000)
            setInteger(MediaFormat.KEY_FRAME_RATE, fps)
            setInteger(MediaFormat.KEY_I_FRAME_INTERVAL, 2)
        }
        video = MediaCodec.createEncoderByType(MediaFormat.MIMETYPE_VIDEO_AVC).apply {
            configure(f, null, null, MediaCodec.CONFIGURE_FLAG_ENCODE); start()
        }
        muxer = MediaMuxer(out.absolutePath, MediaMuxer.OutputFormat.MUXER_OUTPUT_MPEG_4)
    }

    /** One frame of RGBA pixels (width × height × 4). */
    fun frame(rgba: ByteArray) {
        val codec = video ?: return
        var idx: Int
        do { idx = codec.dequeueInputBuffer(10_000); if (idx < 0) drainVideo(false) } while (idx < 0)
        val img = codec.getInputImage(idx)!!
        val y = img.planes[0]; val u = img.planes[1]; val v = img.planes[2]
        val yb = y.buffer; val ub = u.buffer; val vb = v.buffer
        for (row in 0 until height) {
            var p = row * width * 4
            var yp = row * y.rowStride
            val uvRow = row % 2 == 0
            val uvp = (row / 2) * u.rowStride; val vvp = (row / 2) * v.rowStride
            for (col in 0 until width) {
                val r = rgba[p].toInt() and 0xff; val g = rgba[p + 1].toInt() and 0xff; val b = rgba[p + 2].toInt() and 0xff
                yb.put(yp, (((66 * r + 129 * g + 25 * b + 128) shr 8) + 16).toByte())
                if (uvRow && col % 2 == 0) {
                    val c = col / 2
                    ub.put(uvp + c * u.pixelStride, (((-38 * r - 74 * g + 112 * b + 128) shr 8) + 128).toByte())
                    vb.put(vvp + c * v.pixelStride, (((112 * r - 94 * g - 18 * b + 128) shr 8) + 128).toByte())
                }
                p += 4; yp += y.pixelStride
            }
        }
        codec.queueInputBuffer(idx, 0, width * height * 3 / 2, frames * 1_000_000L / fps, 0)
        frames++
        drainVideo(false)
    }

    /** Finishes the file; returns it. */
    fun end(): File {
        val codec = video!!
        var idx: Int
        do { idx = codec.dequeueInputBuffer(10_000); if (idx < 0) drainVideo(false) } while (idx < 0)
        codec.queueInputBuffer(idx, 0, 0, frames * 1_000_000L / fps, MediaCodec.BUFFER_FLAG_END_OF_STREAM)
        drainVideo(true)
        release()
        return out
    }

    fun release() {
        try { video?.stop() } catch (_: Exception) {}
        try { video?.release() } catch (_: Exception) {}
        try { if (started) muxer?.stop() } catch (_: Exception) {}
        try { muxer?.release() } catch (_: Exception) {}
        video = null; muxer = null
    }

    private fun drainVideo(toEnd: Boolean) {
        val codec = video ?: return
        val info = MediaCodec.BufferInfo()
        while (true) {
            val idx = codec.dequeueOutputBuffer(info, if (toEnd) 10_000 else 0)
            when {
                idx == MediaCodec.INFO_TRY_AGAIN_LATER -> if (!toEnd) return
                idx == MediaCodec.INFO_OUTPUT_FORMAT_CHANGED -> startMuxer(codec.outputFormat)
                idx >= 0 -> {
                    val buf = codec.getOutputBuffer(idx)!!
                    if (info.flags and MediaCodec.BUFFER_FLAG_CODEC_CONFIG != 0) info.size = 0
                    if (info.size > 0 && started) {
                        buf.position(info.offset); buf.limit(info.offset + info.size)
                        muxer!!.writeSampleData(videoTrack, buf, info)
                    }
                    codec.releaseOutputBuffer(idx, false)
                    if (info.flags and MediaCodec.BUFFER_FLAG_END_OF_STREAM != 0) return
                }
            }
        }
    }

    private fun startMuxer(videoFormat: MediaFormat) {
        val m = muxer!!
        videoTrack = m.addTrack(videoFormat)
        audioFormat?.let { audioTrack = m.addTrack(it) }
        m.start(); started = true
        if (audioTrack >= 0) {
            val info = MediaCodec.BufferInfo()
            for (s in audioSamples) {
                info.set(0, s.data.size, s.timeUs, s.flags)
                m.writeSampleData(audioTrack, ByteBuffer.wrap(s.data), info)
            }
        }
        audioSamples.clear()
    }

    // ───────── audio ─────────

    private class Wav(val rate: Int, val channels: Int, val pcm: ShortArray)

    private fun readWav(path: String): Wav? = try {
        RandomAccessFile(path, "r").use { f ->
            val bytes = ByteArray(f.length().toInt()); f.readFully(bytes)
            val bb = ByteBuffer.wrap(bytes).order(ByteOrder.LITTLE_ENDIAN)
            var pos = 12; var rate = 22050; var ch = 1; var data: ShortArray? = null
            while (pos + 8 <= bytes.size) {
                val id = String(bytes, pos, 4); val size = bb.getInt(pos + 4)
                if (id == "fmt ") { ch = bb.getShort(pos + 10).toInt(); rate = bb.getInt(pos + 12) }
                if (id == "data") {
                    val n = minOf(size, bytes.size - pos - 8) / 2
                    data = ShortArray(n) { bb.getShort(pos + 8 + it * 2) }
                    break
                }
                pos += 8 + size + (size and 1)
            }
            data?.let { Wav(rate, ch, it) }
        }
    } catch (_: Exception) { null }

    private fun encodeAudio(segments: List<Pair<String, Long>>, totalMs: Long) {
        val wavs = segments.mapNotNull { (p, start) -> readWav(p)?.let { it to start } }
        if (wavs.isEmpty()) return
        val rate = wavs[0].first.rate
        val mix = ShortArray((totalMs * rate / 1000).toInt() + rate)
        for ((w, start) in wavs) {
            val mono = if (w.channels == 2) ShortArray(w.pcm.size / 2) { ((w.pcm[it * 2] + w.pcm[it * 2 + 1]) / 2).toShort() } else w.pcm
            val step = w.rate.toDouble() / rate // naive resample if a voice used another rate
            val at = (start * rate / 1000).toInt()
            var i = 0
            while (true) {
                val src = (i * step).toInt(); if (src >= mono.size || at + i >= mix.size) break
                mix[at + i] = mono[src]; i++
            }
        }
        val fmt = MediaFormat.createAudioFormat(MediaFormat.MIMETYPE_AUDIO_AAC, rate, 1).apply {
            setInteger(MediaFormat.KEY_AAC_PROFILE, MediaCodecInfo.CodecProfileLevel.AACObjectLC)
            setInteger(MediaFormat.KEY_BIT_RATE, 96_000)
            setInteger(MediaFormat.KEY_MAX_INPUT_SIZE, 16384)
        }
        val enc = MediaCodec.createEncoderByType(MediaFormat.MIMETYPE_AUDIO_AAC)
        enc.configure(fmt, null, null, MediaCodec.CONFIGURE_FLAG_ENCODE); enc.start()
        val info = MediaCodec.BufferInfo()
        var off = 0; var inputDone = false
        while (true) {
            if (!inputDone) {
                val idx = enc.dequeueInputBuffer(10_000)
                if (idx >= 0) {
                    val buf = enc.getInputBuffer(idx)!!; buf.clear()
                    val n = minOf(buf.capacity() / 2, mix.size - off)
                    val timeUs = off * 1_000_000L / rate
                    if (n <= 0) { enc.queueInputBuffer(idx, 0, 0, timeUs, MediaCodec.BUFFER_FLAG_END_OF_STREAM); inputDone = true }
                    else {
                        val bb = buf.order(ByteOrder.LITTLE_ENDIAN)
                        for (k in 0 until n) bb.putShort(mix[off + k])
                        enc.queueInputBuffer(idx, 0, n * 2, timeUs, 0); off += n
                    }
                }
            }
            val o = enc.dequeueOutputBuffer(info, 10_000)
            if (o == MediaCodec.INFO_OUTPUT_FORMAT_CHANGED) audioFormat = enc.outputFormat
            else if (o >= 0) {
                val buf = enc.getOutputBuffer(o)!!
                if (info.size > 0 && info.flags and MediaCodec.BUFFER_FLAG_CODEC_CONFIG == 0) {
                    val data = ByteArray(info.size); buf.position(info.offset); buf.get(data)
                    audioSamples.add(Sample(data, info.presentationTimeUs, info.flags))
                }
                enc.releaseOutputBuffer(o, false)
                if (info.flags and MediaCodec.BUFFER_FLAG_END_OF_STREAM != 0) break
            }
        }
        enc.stop(); enc.release()
    }

    companion object {
        /** Length of a WAV file in milliseconds (0 if unreadable). */
        fun wavMs(path: String): Long = try {
            RandomAccessFile(path, "r").use { f ->
                val head = ByteArray(minOf(f.length(), 4096L).toInt()); f.readFully(head)
                val bb = ByteBuffer.wrap(head).order(ByteOrder.LITTLE_ENDIAN)
                var pos = 12; var rate = 22050; var ch = 1; var bits = 16; var ms = 0L
                while (pos + 8 <= head.size) {
                    val id = String(head, pos, 4); val size = bb.getInt(pos + 4)
                    if (id == "fmt ") { ch = bb.getShort(pos + 10).toInt(); rate = bb.getInt(pos + 12); bits = bb.getShort(pos + 22).toInt() }
                    if (id == "data") {
                        val dataBytes = minOf(size.toLong() and 0xffffffffL, f.length() - pos - 8)
                        ms = dataBytes * 1000 / (rate.toLong() * ch * (bits / 8)); break
                    }
                    pos += 8 + size + (size and 1)
                }
                ms
            }
        } catch (_: Exception) { 0L }

        /** Copies the finished file into the phone's gallery (Movies/BiblicalMirage); returns its content URI. */
        fun saveToGallery(ctx: Context, file: File, name: String): String {
            if (Build.VERSION.SDK_INT >= 29) {
                val values = ContentValues().apply {
                    put(MediaStore.Video.Media.DISPLAY_NAME, name)
                    put(MediaStore.Video.Media.MIME_TYPE, "video/mp4")
                    put(MediaStore.Video.Media.RELATIVE_PATH, Environment.DIRECTORY_MOVIES + "/BiblicalMirage")
                }
                val uri = ctx.contentResolver.insert(MediaStore.Video.Media.EXTERNAL_CONTENT_URI, values)!!
                ctx.contentResolver.openOutputStream(uri)!!.use { o -> file.inputStream().use { it.copyTo(o) } }
                return uri.toString()
            }
            val dir = File(ctx.getExternalFilesDir(Environment.DIRECTORY_MOVIES), "BiblicalMirage").apply { mkdirs() }
            val dest = File(dir, name); file.copyTo(dest, overwrite = true)
            return android.net.Uri.fromFile(dest).toString()
        }
    }
}

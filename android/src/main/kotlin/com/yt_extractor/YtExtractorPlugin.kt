package com.yt_extractor

import android.os.Handler
import android.os.Looper
import android.util.Log
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result
import java.io.IOException
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicBoolean
import org.schabi.newpipe.extractor.NewPipe
import org.schabi.newpipe.extractor.exceptions.ExtractionException
import org.schabi.newpipe.extractor.exceptions.ReCaptchaException

/**
 * Flutter plugin exposing the NewPipe Extractor over a MethodChannel.
 *
 * Extraction is inherently blocking and slow, so every call runs on a
 * bounded [WORKER_EXECUTOR] and the result is delivered on the main
 * thread. Failures are surfaced with a stable error [code] so the Dart
 * side can map them to typed exceptions.
 */
class YtExtractorPlugin : FlutterPlugin, MethodCallHandler {
    private lateinit var channel: MethodChannel
    private val sessions = ExtractorSessions()
    private val initialized = AtomicBoolean(false)

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(binding.binaryMessenger, CHANNEL)
        channel.setMethodCallHandler(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
        sessions.clear()
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        WORKER_EXECUTOR.execute {
            try {
                val output = handle(call)
                postResult { result.success(output) }
            } catch (e: ReCaptchaException) {
                postResult { result.error(CODE_RE_CAPTCHA, e.message, null) }
            } catch (e: IOException) {
                postResult { result.error(CODE_NETWORK, e.message, null) }
            } catch (e: SessionExpiredException) {
                postResult { result.error(CODE_SESSION_EXPIRED, e.message, null) }
            } catch (e: NotFoundException) {
                postResult { result.error(CODE_NOT_FOUND, e.message, null) }
            } catch (e: IllegalArgumentException) {
                postResult { result.error(CODE_INVALID_ARGUMENT, e.message, null) }
            } catch (e: ExtractionException) {
                postResult { result.error(CODE_EXTRACTION, e.message, null) }
            } catch (e: Exception) {
                Log.w(TAG, "Method '${call.method}' failed", e)
                postResult { result.error(CODE_EXTRACTION, e.message ?: "Extraction error", null) }
            }
        }
    }

    private fun handle(call: MethodCall): Any? = when (call.method) {
        "init" -> {
            initNewPipe()
            true
        }
        "getServiceByUrl" -> ExtractorWorkers.serviceInfo(call.stringArg("url"))
        "getServices" -> ExtractorWorkers.services()
        "getStreamInfo" -> ExtractorWorkers.streamInfo(
            call.stringArg("url"),
            call.boolOrNullArg("includeRelated") ?: false
        )
        "getRelatedStreams" -> ExtractorWorkers.relatedStreams(call.stringArg("url"))
        "search" -> ExtractorWorkers.startSearch(
            sessions,
            call.stringArg("query"),
            call.stringOrNullArg("filter"),
            call.intOrNullArg("serviceId")
        )
        "getSuggestions" -> ExtractorWorkers.suggestions(call.stringArg("query"))
        "getComments" -> ExtractorWorkers.startComments(sessions, call.stringArg("url"))
        "getChannel" -> ExtractorWorkers.channelInfo(sessions, call.stringArg("url"))
        "getChannelTabs" -> ExtractorWorkers.channelTabs(call.stringArg("url"))
        "getChannelTab" -> ExtractorWorkers.channelTab(sessions, call.stringArg("url"))
        "getPlaylist" -> ExtractorWorkers.playlistInfo(sessions, call.stringArg("url"))
        "getKiosks" -> ExtractorWorkers.kiosks(call.intOrNullArg("serviceId"))
        "getKiosk" -> ExtractorWorkers.startKiosk(
            sessions,
            call.stringOrNullArg("kioskId"),
            call.intOrNullArg("serviceId")
        )
        "loadMore" -> ExtractorWorkers.loadMore(sessions, call.stringArg("sessionId"))
        "loadMoreComments" -> ExtractorWorkers.loadMoreComments(
            sessions,
            call.stringArg("sessionId")
        )
        "dispose" -> {
            sessions.remove(call.stringArg("sessionId"))
            true
        }
        else -> throw IllegalArgumentException("Unknown method: ${call.method}")
    }

    private fun postResult(block: () -> Unit) {
        Handler(Looper.getMainLooper()).post { block() }
    }

    private fun initNewPipe() {
        if (initialized.get()) return
        synchronized(this) {
            if (initialized.get()) return
            NewPipe.init(ExtractorDownloader)
            initialized.set(true)
        }
    }

    private fun MethodCall.stringArg(key: String): String =
        argument<String>(key) ?: throw IllegalArgumentException("Missing argument '$key'")

    private fun MethodCall.stringOrNullArg(key: String): String? = argument(key)

    // Dart ints cross the channel as JVM `Long`, so coerce both forms.
    private fun MethodCall.intOrNullArg(key: String): Int? =
        when (val value = argument<Any>(key)) {
            is Int -> value
            is Long -> value.toInt()
            else -> null
        }

    private fun MethodCall.boolOrNullArg(key: String): Boolean? = argument(key)

    companion object {
        private const val CHANNEL = "yt_extractor"

        // Stable error codes, mirrored by ExtractorErrorCode on the Dart side.
        private const val CODE_RE_CAPTCHA = "re_captcha"
        private const val CODE_NETWORK = "network"
        private const val CODE_SESSION_EXPIRED = "session_expired"
        private const val CODE_NOT_FOUND = "not_found"
        private const val CODE_INVALID_ARGUMENT = "invalid_argument"
        private const val CODE_EXTRACTION = "extraction"

        // Bounded, daemon worker pool: extraction is IO-heavy but we never
        // want unbounded thread growth or non-daemon threads pinning the JVM.
        private val WORKER_EXECUTOR: ExecutorService = Executors.newFixedThreadPool(
            WORKER_POOL_SIZE
        ) { runnable ->
            Thread(runnable, "yt-extractor-worker").apply { isDaemon = true }
        }
    }
}

private const val WORKER_POOL_SIZE = 4

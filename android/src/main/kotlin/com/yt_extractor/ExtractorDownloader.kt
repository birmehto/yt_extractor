package com.yt_extractor

import java.util.concurrent.TimeUnit
import okhttp3.MediaType.Companion.toMediaType
import okhttp3.OkHttpClient
import okhttp3.RequestBody.Companion.toRequestBody
import okhttp3.Request as OkRequest
import org.schabi.newpipe.extractor.downloader.Downloader
import org.schabi.newpipe.extractor.downloader.Request
import org.schabi.newpipe.extractor.downloader.Response
import org.schabi.newpipe.extractor.exceptions.ReCaptchaException

/**
 * HTTP layer used by the NewPipe Extractor.
 *
 * HTTP 429 (rate limiting) is surfaced as a [ReCaptchaException] so the
 * extractor can report a captcha challenge, and HTTP 404 as a
 * [NotFoundException] so callers get a typed "not found" error instead of
 * a generic extraction failure.
 */
object ExtractorDownloader : Downloader() {
    private val client = OkHttpClient.Builder()
        .connectTimeout(30, TimeUnit.SECONDS)
        .readTimeout(30, TimeUnit.SECONDS)
        .build()

    override fun execute(request: Request): Response {
        val body = request.dataToSend()
            ?.toRequestBody("application/json; charset=utf-8".toMediaType())

        val builder = OkRequest.Builder()
            .url(request.url())
            .method(request.httpMethod(), body)
            .addHeader("User-Agent", USER_AGENT)

        request.headers().forEach { (name, values) ->
            builder.removeHeader(name)
            values.forEach { builder.addHeader(name, it) }
        }

        client.newCall(builder.build()).execute().use { response ->
            if (response.code == 429) {
                throw ReCaptchaException("reCaptcha Challenge requested", request.url())
            }
            if (response.code == 404) {
                throw NotFoundException(
                    "Resource not found (HTTP 404): ${request.url()}"
                )
            }
            val responseBody = response.body?.string()
            return Response(
                response.code,
                response.message,
                response.headers.toMultimap(),
                responseBody,
                response.request.url.toString()
            )
        }
    }

    private const val USER_AGENT =
        "Mozilla/5.0 (Windows NT 10.0; Win64; x64; rv:140.0) Gecko/20100101 Firefox/140.0"
}

/** Thrown when the requested resource is missing (HTTP 404). */
class NotFoundException(message: String) : Exception(message)

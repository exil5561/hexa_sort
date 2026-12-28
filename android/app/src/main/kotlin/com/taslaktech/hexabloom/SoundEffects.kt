package com.taslaktech.hexabloom

import android.content.Context
import android.media.AudioAttributes
import android.media.SoundPool
import io.flutter.FlutterInjector
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.StandardMethodCodec

/**
 * Plays short sounds. Every call runs on a background queue, because starting
 * a sound can take tens of milliseconds and the main thread also draws.
 */
class SoundEffects(context: Context, messenger: BinaryMessenger) {
    private val assets = context.applicationContext.assets
    private val pool = SoundPool.Builder()
        .setMaxStreams(8)
        .setAudioAttributes(
            AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_GAME)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build(),
        )
        .build()

    // Only touched on the background queue, which runs one call at a time.
    private val sounds = HashMap<String, Int>()

    private val channel = MethodChannel(
        messenger,
        "hexa_bloom/sounds",
        StandardMethodCodec.INSTANCE,
        messenger.makeBackgroundTaskQueue(),
    )

    init {
        channel.setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "load" -> {
                        load(call.arguments as String)
                        result.success(null)
                    }
                    "play" -> {
                        val volume = call.argument<Double>("volume")!!.toFloat()
                        val sound = load(call.argument<String>("asset")!!)
                        pool.play(sound, volume, volume, 1, 0, 1f)
                        result.success(null)
                    }
                    "stopAll" -> {
                        // Never resume old one-shots. New play calls start normally.
                        pool.autoPause()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            } catch (error: Exception) {
                result.error("sound", error.message, null)
            }
        }
    }

    private fun load(asset: String): Int = sounds.getOrPut(asset) {
        val key = FlutterInjector.instance().flutterLoader()
            .getLookupKeyForAsset(asset)
        assets.openFd(key).use { pool.load(it, 1) }
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
        pool.release()
    }
}

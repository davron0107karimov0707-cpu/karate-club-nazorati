package com.example.karate_nazorat

import android.media.AudioManager
import android.media.ToneGenerator
import android.speech.tts.TextToSpeech
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.Locale

class MainActivity : FlutterActivity(), TextToSpeech.OnInitListener {
    private val CHANNEL = "karate_nazorat/tts"
    private var tts: TextToSpeech? = null
    private var ttsTayyor = false

    override fun onInit(status: Int) {
        if (status == TextToSpeech.SUCCESS) {
            val tillar = listOf(
                Locale("uz", "UZ"),
                Locale("tr", "TR"),
                Locale("ru", "RU"),
                Locale.US,
                Locale.getDefault()
            )
            for (til in tillar) {
                val res = tts?.setLanguage(til)
                if (res != TextToSpeech.LANG_MISSING_DATA && res != TextToSpeech.LANG_NOT_SUPPORTED) {
                    break
                }
            }
            tts?.setSpeechRate(0.95f)
            tts?.setPitch(1.0f)
            ttsTayyor = true
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        if (tts == null) {
            tts = TextToSpeech(applicationContext, this)
        }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "speak") {
                val matn = call.argument<String>("text") ?: ""
                try {
                    val tone = ToneGenerator(AudioManager.STREAM_MUSIC, 90)
                    tone.startTone(ToneGenerator.TONE_PROP_ACK, 180)
                } catch (_: Exception) {}

                if (ttsTayyor && matn.isNotEmpty()) {
                    tts?.speak(matn, TextToSpeech.QUEUE_FLUSH, null, "davomat_tts")
                }
                result.success(true)
            } else {
                result.notImplemented()
            }
        }
    }

    override fun onDestroy() {
        tts?.stop()
        tts?.shutdown()
        super.onDestroy()
    }
}

package com.example.numeride

import android.speech.tts.TextToSpeech
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.Locale

class MainActivity : FlutterActivity() {
    private var narrator: TextToSpeech? = null
    private var narratorReady = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        narrator = TextToSpeech(this) { status ->
            val engine = narrator
            if (status == TextToSpeech.SUCCESS && engine != null) {
                val languageStatus = engine.setLanguage(Locale.US)
                narratorReady = languageStatus >= TextToSpeech.LANG_AVAILABLE
                if (!narratorReady) {
                    val englishVoice = engine.voices?.firstOrNull {
                        it.locale.language == "en"
                    }
                    if (englishVoice != null) {
                        engine.voice = englishVoice
                        narratorReady = true
                    }
                }
            }
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "numeride/progress")
            .setMethodCallHandler { call, result ->
                val preferences = getSharedPreferences("numeride_progress", MODE_PRIVATE)
                when (call.method) {
                    "getProgress" -> result.success(preferences.getString("state", null))
                    "saveProgress" -> {
                        val value = call.arguments as? String
                        if (value == null) {
                            result.error("invalid_progress", "Expected a JSON string", null)
                        } else {
                            preferences.edit().putString("state", value).apply()
                            result.success(null)
                        }
                    }
                    "speak" -> {
                        val message = call.arguments as? String
                        if (message == null) {
                            result.error("invalid_text", "Expected text to read", null)
                        } else if (!narratorReady || narrator == null) {
                            result.error("voice_unavailable", "No English voice is available on this device", null)
                        } else {
                            val speakStatus = narrator?.speak(
                                message,
                                TextToSpeech.QUEUE_FLUSH,
                                null,
                                "numeride-discussion",
                            )
                            if (speakStatus == TextToSpeech.ERROR) {
                                result.error("speech_failed", "The device could not start speech output", null)
                            } else {
                                result.success(null)
                            }
                        }
                    }
                    "stopSpeech" -> {
                        narrator?.stop()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun onDestroy() {
        narrator?.stop()
        narrator?.shutdown()
        narrator = null
        super.onDestroy()
    }
}

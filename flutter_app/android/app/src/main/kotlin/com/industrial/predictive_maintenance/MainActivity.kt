package com.industrial.predictive_maintenance

import android.media.AudioManager
import android.media.ToneGenerator
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.industrial.predictive_maintenance/alarm"
    private var toneGenerator: ToneGenerator? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "playAlarm" -> {
                    playAlarm()
                    result.success(null)
                }
                "stopAlarm" -> {
                    stopAlarm()
                    result.success(null)
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    private fun playAlarm() {
        if (toneGenerator == null) {
            // Volume maximum pour l'alarme
            toneGenerator = ToneGenerator(AudioManager.STREAM_ALARM, 100)
        }
        // Joue un son d'alerte très fort pendant 6 secondes (6000 ms)
        toneGenerator?.startTone(ToneGenerator.TONE_CDMA_EMERGENCY_RINGBACK, 6000)
    }

    private fun stopAlarm() {
        toneGenerator?.stopTone()
    }
}


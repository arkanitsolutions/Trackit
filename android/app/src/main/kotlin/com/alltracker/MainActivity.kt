package com.alltracker

import android.content.Context
import android.os.Build
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import com.ryanheise.audioservice.AudioServiceActivity

class MainActivity: AudioServiceActivity() {
    private val CHANNEL = "com.alltracker/haptic"
    private var vibrator: Vibrator? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        vibrator = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            val vibratorManager = getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as VibratorManager
            vibratorManager.defaultVibrator
        } else {
            @Suppress("DEPRECATION")
            getSystemService(Context.VIBRATOR_SERVICE) as Vibrator
        }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "isAvailable" -> {
                    result.success(vibrator?.hasVibrator() ?: false)
                }
                "light" -> {
                    triggerVibration(50, 0.3)
                    result.success(null)
                }
                "medium" -> {
                    triggerVibration(100, 0.5)
                    result.success(null)
                }
                "heavy" -> {
                    triggerVibration(150, 0.8)
                    result.success(null)
                }
                "selection" -> {
                    triggerVibration(10, 0.2)
                    result.success(null)
                }
                "success" -> {
                    triggerPattern(longArrayOf(0, 50, 50, 50), intArrayOf(0, 128, 0, 128))
                    result.success(null)
                }
                "warning" -> {
                    triggerPattern(longArrayOf(0, 100, 50, 100), intArrayOf(0, 200, 0, 200))
                    result.success(null)
                }
                "error" -> {
                    triggerPattern(longArrayOf(0, 100, 100, 100), intArrayOf(0, 255, 0, 255))
                    result.success(null)
                }
                "custom" -> {
                    val intensity = call.argument<Double>("intensity") ?: 0.5
                    val duration = call.argument<Int>("duration") ?: 100
                    triggerVibration(duration.toLong(), intensity)
                    result.success(null)
                }
                "dispose" -> {
                    vibrator?.cancel()
                    result.success(null)
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    private fun triggerVibration(duration: Long, intensity: Double) {
        vibrator?.let { vib ->
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                val amplitudeValue = (intensity * 255).toInt().coerceIn(1, 255)
                val effect = VibrationEffect.createOneShot(duration, amplitudeValue)
                vib.vibrate(effect)
            } else {
                @Suppress("DEPRECATION")
                vib.vibrate(duration)
            }
        }
    }

    private fun triggerPattern(timings: LongArray, amplitudes: IntArray) {
        vibrator?.let { vib ->
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                val effect = VibrationEffect.createWaveform(timings, amplitudes, -1)
                vib.vibrate(effect)
            } else {
                @Suppress("DEPRECATION")
                vib.vibrate(timings, -1)
            }
        }
    }
}


package nl.ridecard.ridecard

import android.content.Context
import android.media.AudioManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Adds a small "ridecard/audio" channel so the driver card's read-aloud can
 * be heard outside or in traffic: the media volume goes to maximum while the
 * card is read, then back to where the driver had it.
 */
class MainActivity : FlutterActivity() {
    private var savedVolume: Int? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val audio = getSystemService(Context.AUDIO_SERVICE) as AudioManager
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "ridecard/audio")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "boost" -> {
                        if (savedVolume == null) {
                            savedVolume = audio.getStreamVolume(AudioManager.STREAM_MUSIC)
                        }
                        val max = audio.getStreamMaxVolume(AudioManager.STREAM_MUSIC)
                        audio.setStreamVolume(AudioManager.STREAM_MUSIC, max, 0)
                        result.success(null)
                    }
                    "restore" -> {
                        savedVolume?.let {
                            audio.setStreamVolume(AudioManager.STREAM_MUSIC, it, 0)
                        }
                        savedVolume = null
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun onDestroy() {
        // Never leave the phone at full volume if the app closes mid-speech.
        savedVolume?.let {
            (getSystemService(Context.AUDIO_SERVICE) as AudioManager)
                .setStreamVolume(AudioManager.STREAM_MUSIC, it, 0)
        }
        super.onDestroy()
    }
}

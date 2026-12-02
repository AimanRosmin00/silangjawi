package my.edu.silangjawi

import android.media.MediaPlayer
import android.speech.tts.TextToSpeech
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.loader.FlutterLoader 
import io.flutter.FlutterInjector
import io.flutter.plugin.common.MethodChannel
import java.util.Locale

class MainActivity : FlutterActivity(), TextToSpeech.OnInitListener {
    private var speech: TextToSpeech? = null
    private var speechReady = false
    private var music: MediaPlayer? = null
    private var effect: MediaPlayer? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        speech = TextToSpeech(this, this)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "my.edu.silangjawi/platform")
            .setMethodCallHandler { call, result ->
                try {
                    when (call.method) {
                        "load" -> result.success(getSharedPreferences("silangjawi", MODE_PRIVATE).getString("progress", null))
                        "save" -> {
                            val saved = getSharedPreferences("silangjawi", MODE_PRIVATE).edit()
                                .putString("progress", call.arguments as String).commit()
                            if (saved) result.success(null) else result.error("SAVE", "Tidak dapat menyimpan", null)
                        }
                        "speak" -> {
                            if (speechReady) {
                                val code = speech?.speak(call.arguments as String, TextToSpeech.QUEUE_FLUSH, null, "jawi-word")
                                result.success(code == TextToSpeech.SUCCESS)
                            } else result.success(false)
                        }
                        "stopSpeech" -> { speech?.stop(); result.success(null) }
                        "music" -> {
                            val volume = (call.arguments as Number).toFloat().coerceIn(0f, 1f)
                            if (volume == 0f) music?.pause() else {
                                if (music == null) music = assetPlayer("music.wav", true)
                                music?.setVolume(volume, volume)
                                if (music?.isPlaying == false) music?.start()
                            }
                            result.success(null)
                        }
                        "effect" -> {
                            val args = call.arguments as Map<*, *>
                            val volume = (args["volume"] as Number).toFloat().coerceIn(0f, 1f)
                            if (volume > 0f) {
                                effect?.release()
                                effect = assetPlayer(if (args["correct"] == true) "alhamdulillah.m4a" else "astaghfirullah.m4a", false)
                                effect?.setVolume(volume, volume)
                                effect?.start()
                            }
                            result.success(null)
                        }
                        else -> result.notImplemented()
                    }
                } catch (error: Exception) { result.error("PLATFORM", error.message, null) }
            }
    }
    private fun assetPlayer(name: String, loop: Boolean): MediaPlayer {
        val key = FlutterInjector.instance().flutterLoader().getLookupKeyForAsset("assets/audio/$name")
        val player = MediaPlayer()
        try {
            assets.openFd(key).use { fd -> player.setDataSource(fd.fileDescriptor, fd.startOffset, fd.length) }
            player.isLooping = loop
            player.prepare()
            return player
        } catch (error: Exception) { player.release(); throw error }
    }
    override fun onInit(status: Int) {
        if (status == TextToSpeech.SUCCESS) {
            val language = speech?.setLanguage(Locale.forLanguageTag("ms-MY"))
            speechReady = language != null && language >= TextToSpeech.LANG_AVAILABLE
            speech?.setSpeechRate(0.8f)
        }
    }
    override fun onPause() { music?.pause(); speech?.stop(); super.onPause() }
    override fun onDestroy() {
        music?.release(); effect?.release(); speech?.stop(); speech?.shutdown()
        super.onDestroy()
    }
}

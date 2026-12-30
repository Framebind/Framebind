package dev.framebind.runetwin

import android.os.Bundle
import dev.rune.RuneActivity

/** Hands the string extra `open` to the app as a link, the way Rune passes a start option. */
class MainActivity : RuneActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (savedInstanceState != null) return
        when (val screen = intent.getStringExtra("open")) {
            "feed", "transition" -> runeView.handleOpenUrl("runetwin://$screen")
        }
    }
}

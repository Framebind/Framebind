package dev.framebind.composetwin

object StartScreen {
    const val EXTRA_OPEN = "open"

    /** `off` leaves the footer out, so that a power measurement does not pay for its numbers. */
    const val EXTRA_FOOTER = "footer"

    fun showsFooter(value: String?): Boolean = value != "off"

    fun fromExtra(value: String?): Screen = when (value) {
        "feed" -> Screen.FEED
        "sheets" -> Screen.SHEETS
        "sheets-island" -> Screen.SHEETS_ISLAND
        "transition" -> Screen.TRANSITION
        "live-update" -> Screen.LIVE_UPDATE
        "controls" -> Screen.CONTROLS
        "https" -> Screen.HTTPS
        "platform" -> Screen.PLATFORM
        "images" -> Screen.IMAGES
        "mixed" -> Screen.MIXED
        "refresh" -> Screen.REFRESH
        "grid" -> Screen.GRID
        "sections" -> Screen.SECTIONS
        "glass" -> Screen.GLASS
        else -> Screen.HOME
    }
}

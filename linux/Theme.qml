pragma Singleton
import QtQuick
import QtCore

// Global design tokens for the LibrePods UI.
QtObject {
    id: theme

    // 0 = follow system, 1 = light, 2 = dark (persisted)
    readonly property int mode: store.mode
    function setMode(m) { store.mode = m }

    property Settings store: Settings {
        location: StandardPaths.writableLocation(StandardPaths.ConfigLocation) + "/librepods/ui.conf"
        category: "appearance"
        property int mode: 0
    }

    property SystemPalette systemPalette: SystemPalette { colorGroup: SystemPalette.Active }

    // Qt::ColorScheme::Dark == 2 (Qt >= 6.5), fallback on the palette lightness
    readonly property bool systemDark: Number(Application.styleHints.colorScheme) === 2
                                       || systemPalette.window.hslLightness < 0.45
    readonly property bool dark: mode === 2 || (mode === 0 && systemDark)

    // Surfaces
    readonly property color bg:           dark ? "#0E1014" : "#F2F3F7"
    readonly property color surface:      dark ? "#181B21" : "#FFFFFF"
    readonly property color surface2:     dark ? "#22262E" : "#EEF0F4"
    readonly property color surfaceHover: dark ? "#2B303A" : "#E4E7ED"
    readonly property color segmentSel:   dark ? "#363C47" : "#FFFFFF"
    readonly property color border:       dark ? Qt.rgba(1, 1, 1, 0.07) : Qt.rgba(0, 0, 0, 0.07)
    readonly property color track:        dark ? Qt.rgba(1, 1, 1, 0.10) : Qt.rgba(0, 0, 0, 0.08)
    readonly property color trackOff:     dark ? "#3A3F4A" : "#D5D9E0"

    // Text
    readonly property color text:    dark ? "#F3F5F8" : "#111318"
    readonly property color subtext: dark ? "#98A1AE" : "#6B7280"

    // Accents
    readonly property color accent: "#0A84FF"
    readonly property color green:  "#30D158"
    readonly property color yellow: "#FFD60A"
    readonly property color orange: "#FF9F0A"
    readonly property color red:    "#FF453A"

    readonly property int radius: 18
    readonly property int smallRadius: 10
}

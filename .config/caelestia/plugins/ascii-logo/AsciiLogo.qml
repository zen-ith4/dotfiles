// ASCII logo with falling accent-colored particles.
// Lives INSIDE Caelestia's Background.qml window, so it can never end up under the desktop.
//
// - Scroll wheel over the logo -> resize
// - Drag the logo              -> move
// - Edit logo.txt              -> reloads automatically
import QtQuick
import QtCore
import Quickshell
import Quickshell.Io
import qs.services
import qs.utils

Item {
    id: root

    // Where the art is read from. Change if you keep logo.txt elsewhere.
    property string logoPath: Quickshell.env("HOME") + "/.config/caelestia/plugins/ascii-logo/logo.txt"

    property real logoScale: 1.0
    readonly property real minScale: 0.3
    readonly property real maxScale: 8.0
    readonly property int baseFontPx: 14
    readonly property int maxParticles: 500
    readonly property int spawnPerTick: 2

    // The accent this used before (the palette's primary), kept light in both
    // scheme modes: a light scheme's primary is black, which vanished on the dark
    // desktop, so it falls back to the light counterpart there.
    readonly property color accent: Colours.light ? Colours.palette.m3primaryContainer : Colours.palette.m3primary

    FileView {
        id: logoFile
        path: root.logoPath
        blockLoading: true
        watchChanges: true
        onFileChanged: reload()
    }

    readonly property string logoText: {
        var t = logoFile.text()
        return (t && t.length > 0) ? t.replace(/\s+$/, "") : "logo.txt is empty"
    }

    // ---- particles --------------------------------------------------
    property var particles: []
    property var cells: []
    onLogoTextChanged: rebuildCells()
    Component.onCompleted: rebuildCells()

    function rebuildCells() {
        var out = []
        var lines = logoText.split("\n")
        for (var r = 0; r < lines.length; r++) {
            for (var c = 0; c < lines[r].length; c++) {
                if (lines[r][c] !== " " && lines[r][c] !== "\t")
                    out.push([c, r])
            }
        }
        cells = out
    }

    readonly property int longestLine: {
        var m = 1, ls = logoText.split("\n")
        for (var i = 0; i < ls.length; i++) m = Math.max(m, ls[i].length)
        return m
    }
    readonly property real charW: txt.contentWidth / Math.max(1, longestLine)
    readonly property real lineH: txt.contentHeight / Math.max(1, logoText.split("\n").length)

    function spawn() {
        if (cells.length === 0 || particles.length >= maxParticles) return
        var cell = cells[Math.floor(Math.random() * cells.length)]
        particles.push({
            x: (cell[0] + Math.random()) * charW,
            y: (cell[1] + Math.random()) * lineH,
            vx: (Math.random() - 0.5) * 0.25,
            vy: 0.15 + Math.random() * 0.55,
            life: 1.0,
            decay: 0.004 + Math.random() * 0.008,
            r: 0.6 + Math.random() * 1.2,
            phase: Math.random() * 6.28
        })
    }

    Timer {
        interval: 33
        running: root.visible
        repeat: true
        onTriggered: {
            for (var i = 0; i < root.spawnPerTick; i++) root.spawn()
            var next = []
            for (var j = 0; j < root.particles.length; j++) {
                var p = root.particles[j]
                p.phase += 0.05
                p.x += p.vx + Math.sin(p.phase) * 0.15
                p.y += p.vy
                p.life -= p.decay
                if (p.life > 0) next.push(p)
            }
            root.particles = next
            canvas.requestPaint()
        }
    }

    // Only cover the logo's column and the area below it. A full-screen canvas
    // repainted at 30fps cleared and re-uploaded a 1920x1080 texture every tick,
    // which kept the shell's GUI thread busy even when nothing was on screen.
    Canvas {
        id: canvas
        x: Math.max(0, box.x - 60)
        y: 0
        width: Math.min(root.width - x, Math.max(120, box.width + 120))
        height: root.height
        onPaint: {
            var ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            var ox = box.x - canvas.x
            for (var i = 0; i < root.particles.length; i++) {
                var p = root.particles[i]
                ctx.globalAlpha = Math.max(0, p.life) * 0.9
                ctx.fillStyle = root.accent
                ctx.beginPath()
                ctx.arc(ox + p.x * root.logoScale, box.y + p.y * root.logoScale,
                        p.r * Math.max(0.6, root.logoScale * 0.8), 0, 6.2832)
                ctx.fill()
            }
        }
    }

    // ---- the logo --------------------------------------------------
    property Settings logoSettings: Settings {
        property real x: 120
        property real y: 120
        category: "Plugin_ascii-logo"
    }

    Item {
        id: box
        x: logoSettings.x
        y: logoSettings.y
        onXChanged: logoSettings.x = box.x
        onYChanged: logoSettings.y = box.y
        width: txt.contentWidth * root.logoScale
        height: txt.contentHeight * root.logoScale

        Text {
            id: txt
            text: root.logoText
            color: root.accent
            opacity: 0.92
            textFormat: Text.PlainText
            font.family: "monospace"
            font.pixelSize: root.baseFontPx
            scale: root.logoScale
            transformOrigin: Item.TopLeft
        }

        // Full-screen drag handle (invisible, covers entire screen)
        MouseArea {
            id: dragArea
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton | Qt.MiddleButton
            // `box.contains(x, y)` is not a QML signature (QQuickItem::contains takes a
            // QPointF), so it spammed "Too many arguments" / "Could not convert to
            // QPointF" on every hover. The MouseArea already covers the logo box.
            cursorShape: dragArea.containsMouse ? (dragArea.pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor) : Qt.ArrowCursor
            drag.target: box
            drag.axis: Drag.XAndYAxis
            drag.smoothed: true
            drag.threshold: 5
            onWheel: (w) => {
                var f = w.angleDelta.y > 0 ? 1.1 : 1 / 1.1
                root.logoScale = Math.max(root.minScale, Math.min(root.maxScale, root.logoScale * f))
            }
        }
    }
}

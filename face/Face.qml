import QtQuick 2.6
import Nemo.Configuration 1.0
import "looks.js" as Looks

// The outer screen, 128x160. This shows the phone's own screen file as it is
// and adds to it: other colors, and icons for what is waiting. The home screen
// sets lit, ringing, callerNumber and callerName, which are passed on.
Rectangle {
    id: face
    property bool lit
    property bool ringing
    property string callerNumber
    property string callerName

    property string stock: "file://" + Looks.STOCK
    property var sample: null // { messages, calls, others, alarm, event } in the app's preview
    property var draft: null  // in the app's preview: choices that aren't set yet, by the names below
    property bool plain    // the preview of the phone's own screen, with nothing added

    readonly property var chosen: draft || ({
        look: look_.value, mine: mine_.value, messages: messages_.value, others: others_.value, calls: calls_.value, alarm: alarm_.value, events: events_.value,
        numbers: numbers_.value, moving: moving_.value, small: small_.value, blink: blink_.value, phoneColor: phone_.value,
        gap: gap_.value, lineLook: lineLook_.value, lineMine: lineMine_.value, effect: effect_.value, test: test_.value, call: call_.value,
        music: music_.value, musicUnder: musicUnder_.value, musicShow: musicShow_.value, musicStay: musicStay_.value, charge: charge_.value
    })
    readonly property string look: Looks.now(chosen.look)
    readonly property bool gap: !plain && (chosen.gap === "on" || chosen.look === "gaps") && !(original && phone === "rainbow")
    readonly property string phone: String(chosen.phoneColor)
    readonly property bool original: plain || look === "original" || Looks.name(look) === ""
    readonly property color ink: Looks.own(chosen.look, chosen.mine, "#00ffc6")
    readonly property int messages: plain || chosen.messages === "off" ? 0 : sample ? sample.messages : waiting.item ? waiting.item.messages : 0
    readonly property int others: plain || chosen.others === "off" ? 0 : sample ? sample.others : waiting.item ? waiting.item.others : 0
    readonly property int calls: plain || chosen.calls === "off" ? 0 : sample ? sample.calls || 0 : waiting.item ? waiting.item.calls : 0
    readonly property bool alarm: plain || chosen.alarm === "off" ? false : sample ? !!sample.alarm : !!alarms.item && alarms.item.armed
    readonly property bool event: plain || chosen.events === "off" ? false : sample ? !!sample.event : !!events.item && events.item.count > 0
    // bolt, bars or off
    readonly property string charge: plain || !chosen.charge || !(sample ? sample.charging : power.item && power.item.charging) ? "off" : String(chosen.charge)
    property var battery: null // the outline of the battery in the phone's drawing; without it, nothing is added
    readonly property bool privacy: !!alarms.item && alarms.item.privacy
    readonly property alias stockStatus: screen.status
    property real shift
    property int blinks // half blinks left

    width: 128; height: 160
    color: "black"
    clip: true
    // Drawn dot for dot first and enlarged after, so that every look comes out alike at any size.
    layer.enabled: true
    layer.smooth: true

    // The phone's file picks its colors by a setting, and its rainbow cuts dark
    // lines through the letters. For a new color, point that one reader at a
    // name that isn't set, which gives plain red to recolor. The phone's setting
    // itself stays as it is.
    property var reader: null
    readonly property string base: !original && reader ? "red" : phone
    function aim() { if (reader) reader.key = !original ? Looks.KEYS + "none" : draft ? Looks.KEYS + "preview" : Looks.PHONE_COLOR }
    // A moment later, so that the phone's file and ours never rebuild their pictures at once.
    onOriginalChanged: aiming.restart()
    onDraftChanged: aiming.restart()
    Timer { id: aiming; interval: 30; onTriggered: face.aim() }

    // Clearer letters: the phone's file draws every segment that could be lit,
    // dimmed, behind each letter, which blurs them. Leave those out, and draw the
    // battery number, the date and AM/PM with thicker strokes. "clear" is the small
    // letters, "all" is the clock's too.
    readonly property string clear: plain ? "original" : String(chosen.small)
    property var letters: []   // everything the phone's file writes
    property bool sharpened    // whether the phone's letters have been touched
    property var redrawn: ({}) // and of those, what we write instead: status, date and period
    property var circuit: null // the phone's drawing of the lines
    function sort(parts) {
        for (var i = 0; i < parts.length; ++i) {
            var part = parts[i]
            if (typeof part.requestPaint === "function") circuit = part
            else if (part.glyphs === undefined || part.ghostColor === undefined) sort(part.children)
            else letters.push(part)
        }
    }
    function findBattery(parts) {
        for (var i = 0; i < parts.length; ++i) if (parts[i].width === 23 && parts[i].height === 14 && parts[i].radius === 2) return parts[i]
        return null
    }
    // The phone's own way of drawing a letter, to draw the small ones again.
    readonly property string home: stock.replace(/[^\/]*$/, "")
    property Component glyph: null
    FontLoader { id: lettering; source: face.glyph ? face.home + "VfdNovaCondensed.otf" : "" }
    function sharpen() {
        if (!plain && !glyph) {
            var made = Qt.createComponent(home + "VfdGlyph.qml")
            if (made.status === Component.Ready) glyph = made
        }

        var ours = {}
        if (clear !== "clear" && clear !== "all" && !taken && !sharpened) return
        sharpened = true
        for (var i = 0; i < letters.length; ++i) {
            var part = letters[i], g = part.glyphs, off = g === "time" ? clear === "all" : clear === "clear" || clear === "all"
            // Off again: follow the phone's file as before, rather than load it afresh, which is slow.
            part.ghostColor = off ? "transparent" : g === "status" || g === "small" ? Qt.binding(function () { return screen.item.unlitColor })
                                                                                     : Qt.binding(function () { return screen.item.textGhostColor })
            // The caller's name is a "date" too, of nine letters, and can hold any letter.
            // If an update moves the phone's letters, they stay as they are.
            if (g === "status" || g === "period" || g === "date" && part.cells !== 9) {
                part.opacity = off && glyph || g === "period" && taken ? 0 : 1
                if (off && glyph) ours[g] = part
            }
        }
        redrawn = ours
    }
    onClearChanged: sharpen()

    // The board's lines on their own: another color, or light running through them.
    readonly property color lineInk: Looks.own(chosen.lineLook, chosen.lineMine, "#ff0000")
    readonly property bool linesOwn: !plain && chosen.lineLook !== "same" && chosen.lineLook !== undefined
    readonly property string effect: plain ? "off" : String(chosen.effect)
    readonly property bool linesApart: !!circuit && (linesOwn || effect === "wake" || effect === "pulse" || effect === "breathe")
    property int since // milliseconds since the light set out
    property double ticked
    readonly property int wakeFor: 4400
    readonly property bool glowing: lit && linesApart && (effect === "pulse" || effect === "breathe" || effect === "wake" && since < wakeFor)
    // The display can be told it is lit more than once as it comes on: only a real pause starts the light again.
    property double wentDark
    onLitChanged: if (!lit) wentDark = Date.now(); else { ticked = Date.now(); if (Date.now() - wentDark > 1500) since = 0 }
    onEffectChanged: since = 0
    // By the clock, but never far at once, so that a slow start doesn't skip what there is to see.
    Timer {
        interval: 50; repeat: true; running: face.glowing
        onRunningChanged: face.ticked = Date.now()
        onTriggered: { var t = Date.now(); face.since += Math.max(0, Math.min(120, t - face.ticked)); face.ticked = t }
    }

    // A call or music takes the place of the date and the clock. Without the phone's letters to
    // take away, or to say the time in, what the phone draws stays.
    readonly property bool ours: !plain && letters.length > 0 && glyph !== null
    readonly property bool calling: ours && ringing && chosen.call !== "off"
    readonly property var track: !ours || ringing || chosen.music !== "on" ? null : sample ? sample.track || null : playing.item && playing.item.active ? playing.item : null
    readonly property bool taken: calling || !!track
    readonly property vector4d room: taken ? Qt.vector4d(0, 128, 52, 59) : Qt.vector4d(0, 0, 0, 0)
    // Kept lit while something plays, if the person wants that. The home screen lights the
    // display, not this file: its privacyWake timer holds it lit for a moment, then lets it go
    // out as usual, so it is started again and again. If an update takes that timer away, the
    // display just goes dark as before. The way to do this is from Callback Front Screen (MIT).
    readonly property bool staying: !sample && !!track && track.going && chosen.musicStay === "on"
    function light() { try { if (typeof privacyWake !== "undefined") privacyWake.restart() } catch (e) { console.warn("can't keep the display lit:", e) } }
    Timer { interval: 6000; repeat: true; triggeredOnStart: true; running: face.staying; onTriggered: face.light() }
    onTakenChanged: { tick = 0; sharpen() }
    property int tick
    Timer { interval: 350; repeat: true; running: face.lit && !!stage.item && stage.item.scrolls; onTriggered: ++face.tick }
    // The time of day, small, from the phone's own four digits.
    readonly property string hour: {
        var s = ""
        for (var i = 0; i < letters.length; ++i) if (letters[i].glyphs === "time" && letters[i].cells === 1) s += letters[i].text
        var half = ""
        for (i = 0; i < letters.length; ++i) if (letters[i].glyphs === "period" && letters[i].visible) half = " " + letters[i].text
        return s.length < 3 ? "" : s.slice(0, -2).replace(/^ +/, "") + ":" + s.slice(-2) + half
    }

    readonly property vector4d hole: ringing || icons.width < 1 ? Qt.vector4d(0, 0, 0, 0) : icons.x > 26 ? Qt.vector4d(icons.x - 2, icons.x + icons.width + 2, icons.y - 2, 16)
                                    : Qt.vector4d(4, 124, icons.y - 2, 16) // among the lines at the sides: end them all alike
    readonly property color topInk: !original ? "white" : phone === "rainbow" ? Looks.PHONE.red[1] : (Looks.PHONE[phone] || Looks.PHONE.red)[1]

    ConfigurationValue { id: look_; key: Looks.KEYS + "look"; defaultValue: "original" }
    ConfigurationValue { id: mine_; key: Looks.KEYS + "mine"; defaultValue: "" }
    ConfigurationValue { id: messages_; key: Looks.KEYS + "messages"; defaultValue: "on" }
    ConfigurationValue { id: others_; key: Looks.KEYS + "others"; defaultValue: "on" }
    ConfigurationValue { id: calls_; key: Looks.KEYS + "calls"; defaultValue: "on" }
    ConfigurationValue { id: alarm_; key: Looks.KEYS + "alarm"; defaultValue: "on" }
    ConfigurationValue { id: events_; key: Looks.KEYS + "events"; defaultValue: "1" } // days ahead, or off
    ConfigurationValue { id: numbers_; key: Looks.KEYS + "numbers"; defaultValue: "after" }
    ConfigurationValue { id: small_; key: Looks.KEYS + "small"; defaultValue: "original" } // clear or all
    ConfigurationValue { id: gap_; key: Looks.KEYS + "gap"; defaultValue: "off" }
    ConfigurationValue { id: lineLook_; key: Looks.KEYS + "lineLook"; defaultValue: "same" }
    ConfigurationValue { id: lineMine_; key: Looks.KEYS + "lineMine"; defaultValue: "" }
    ConfigurationValue { id: effect_; key: Looks.KEYS + "effect"; defaultValue: "off" } // wake, pulse or breathe
    ConfigurationValue { id: test_; key: Looks.KEYS + "test"; defaultValue: "off" }
    ConfigurationValue { id: call_; key: Looks.KEYS + "call"; defaultValue: "on" }
    ConfigurationValue { id: music_; key: Looks.KEYS + "music"; defaultValue: "off" }
    ConfigurationValue { id: musicUnder_; key: Looks.KEYS + "musicUnder"; defaultValue: "artist" }
    ConfigurationValue { id: musicShow_; key: Looks.KEYS + "musicShow"; defaultValue: "left" }
    ConfigurationValue { id: musicStay_; key: Looks.KEYS + "musicStay"; defaultValue: "off" }
    ConfigurationValue { id: charge_; key: Looks.KEYS + "charge"; defaultValue: "bolt" }
    ConfigurationValue { id: moving_; key: Looks.KEYS + "moving"; defaultValue: "off" }
    ConfigurationValue { id: blink_; key: Looks.KEYS + "blink"; defaultValue: "off" }
    ConfigurationValue { id: phone_; key: Looks.PHONE_COLOR; defaultValue: "" }

    // Only while lit, to spare the battery.
    Timer {
        interval: 100; repeat: true
        running: face.lit && (chosen.moving === "on" || chosen.moving === "reverse") && Looks.moves(face.look)
        onTriggered: face.shift = (face.shift + (chosen.moving === "reverse" ? 0.98 : 0.02)) % 1
        onRunningChanged: if (!running) face.shift = 0
    }
    Timer { interval: 400; repeat: true; running: face.lit && face.blinks > 0; onTriggered: --face.blinks }

    Item {
        anchors.fill: parent
        layer.smooth: true // as the phone draws its lines, if the screen is ever not dot for dot
        layer.enabled: true // always: turning it on and off as the phone's file does the same with its own is asking for trouble
        layer.effect: Tint { look: face.original ? "" : face.look; mine: face.ink; peak: Looks.peak(face.base); shift: face.shift; outer: !face.sample; cut: face.gap; ringing: face.ringing; board: true; hole: face.hole; room: face.room }
        Loader {
            id: screen
            anchors.fill: parent
            source: face.stock
            onLoaded: {
                face.reader = null
                for (var i = 0; i < item.resources.length; ++i)
                    if (item.resources[i].key === Looks.PHONE_COLOR) face.reader = item.resources[i]
                face.aim()
                face.letters = []
                face.sharpened = false
                face.redrawn = {}
                face.circuit = null
                face.battery = face.findBattery(item.children)
                face.sort(item.children)
                face.letters = face.letters.slice() // so that what depends on it notices
                face.sharpen()
                item.lit = Qt.binding(function () { return face.lit })
                item.ringing = Qt.binding(function () { return face.ringing })
                item.callerNumber = Qt.binding(function () { return face.callerNumber })
                item.callerName = Qt.binding(function () { return face.callerName })
            }
        }
        // Beside the signal bars, in the top bar's color, which is red under the rainbow.
        Pixels {
            visible: face.alarm && !face.privacy
            x: 37; y: 12
            rows: Looks.BELL
            ink: face.topInk
        }
        Written { part: face.redrawn.status || null; glyph: face.glyph; family: lettering.name; x: part ? part.x : 0; y: part ? part.y : 0; ink: face.topInk }
        Charging {
            visible: !!face.battery && face.charge !== "off"
            x: face.battery ? face.battery.x : 0; y: face.battery ? face.battery.y : 0
            bars: face.charge === "bars"
            bolt: face.charge === "bolt"
            lit: face.lit; example: !!face.sample
            level: face.battery && screen.item ? screen.item.batteryLevel : 0
            ink: face.topInk
            dim: face.battery && screen.item ? screen.item.unlitColor : "black"
            faint: face.battery && screen.item ? screen.item.unlitOpacity * 0.9 : 0
        }
        // If an update ever moves the phone's own file, there is still a clock.
        Text {
            id: spare
            property date now: new Date()
            anchors.centerIn: parent
            visible: screen.status === Loader.Error
            color: "white"; font.pixelSize: 36
            text: Qt.formatTime(now, "hh:mm")
            Timer { interval: 1000; repeat: true; triggeredOnStart: true; running: spare.visible && face.lit; onTriggered: spare.now = new Date() }
        }
    }

    // The date and AM/PM, when we write them. Under the phone's rainbow they get its stripes, uncut.
    Item {
        anchors.fill: parent
        visible: !!face.redrawn.date && !face.taken
        layer.enabled: true
        layer.effect: Tint {
            look: !face.original ? face.look : face.phone === "rainbow" ? "stripes" : "plain"
            mine: !face.original ? face.ink : (Looks.PHONE[face.phone] || Looks.PHONE.red)[1]
            shift: face.shift
            outer: !face.original && !face.sample
            whole: face.original || face.gap
        }
        Written { part: face.redrawn.date || null; glyph: face.glyph; family: lettering.name; x: part ? part.x : 0; y: part ? part.y : 0 }
        Written { part: face.redrawn.period || null; glyph: face.glyph; family: lettering.name; x: part ? part.x - 3 : 0; y: part ? part.y : 0 }
    }

    // The lines, taken out of the phone's drawing and put back on top.
    Loader {
        anchors.fill: parent
        active: used; visible: face.linesApart
        property bool used // once made, it stays
        readonly property bool wanted: face.linesApart
        onWantedChanged: if (wanted) used = true
        Component.onCompleted: if (wanted) used = true
        sourceComponent: Tint {
            source: ShaderEffectSource { sourceItem: face.circuit; hideSource: face.linesApart }
            property variant source
            opacity: 0.85 // as the phone's file draws them
            look: face.linesOwn ? "mine" : face.original ? "" : face.look
            mine: face.linesOwn ? face.lineInk : face.ink
            peak: Looks.peak(face.base); shift: face.shift
            outer: !face.sample; board: true; ringing: face.ringing; hole: face.hole; room: face.room
            // When lit: wait for the display to come up, then two rings, and the lines come up with them.
            readonly property int t: face.since - 600
            ring: !face.glowing || face.effect === "breathe" ? 1000 : face.effect === "wake" ? (t < 0 ? -30 : t % 1900 / 12 - 20) : face.since % 2400 / 16
            light: !face.glowing ? Qt.vector3d(1, 1, 0)
                 : face.effect === "breathe" ? Qt.vector3d(1, 0.65 + 0.35 * Math.cos(face.since / 4000 * 2 * Math.PI), 0)
                 : face.effect === "wake" ? (t < 1900 ? Qt.vector3d(0.3, 0.65, 1.8) : Qt.vector3d(0.65, 1, 1.8)) : Qt.vector3d(0.55, 0.55, 1.8)
        }
    }

    // A call, or what is playing, in the same colors.
    Item {
        anchors.fill: parent
        visible: face.taken
        layer.enabled: visible
        layer.effect: Tint {
            look: !face.original ? face.look : face.phone === "rainbow" ? "stripes" : "plain"
            mine: !face.original ? face.ink : (Looks.PHONE[face.phone] || Looks.PHONE.red)[1]
            shift: face.shift
            outer: !face.original && !face.sample
            tall: face.calling ? 20 : 17; start: face.calling ? 60 : 54
        }
        Loader { id: stage; y: 52; sourceComponent: face.calling ? caller : face.track ? music : null }
        Component { id: caller; Caller { name: face.callerName; number: face.callerNumber; tick: face.tick; glyph: face.glyph; family: lettering.name } }
        Component { id: music; Music { track: face.track; under: String(chosen.musicUnder); show: String(chosen.musicShow); lit: face.lit; tick: face.tick; glyph: face.glyph; family: lettering.name } }
        Line { visible: !!face.track; y: 113; small: true; text: face.hour; glyph: face.glyph; family: lettering.name }
        Pixels { visible: face.calling; anchors.horizontalCenter: parent.horizontalCenter; y: 118; rows: Looks.RINGING }
    }
    Loader { id: playing; active: !face.sample && chosen.music === "on"; source: "Playing.qml"; onLoaded: item.lit = Qt.binding(function () { return face.lit }) }

    // Each on its own, so that a problem with one leaves the clock and the rest working.
    Loader { id: waiting; active: !face.sample; source: "Waiting.qml"; onLoaded: item.lit = Qt.binding(function () { return face.lit }) }
    Loader { id: power; active: !face.sample && chosen.charge !== "off"; source: "Power.qml" }
    Loader { id: alarms; active: !face.sample && chosen.alarm !== "off"; source: "Alarms.qml" }
    Loader {
        id: events
        active: !face.sample && chosen.events !== "off"
        source: "Events.qml"
        onLoaded: {
            item.days = Qt.binding(function () { return Math.max(1, Number(chosen.events) || 1) })
            item.lit = Qt.binding(function () { return face.lit })
        }
    }
    Connections {
        target: waiting.item
        ignoreUnknownSignals: true
        onArrived: if (chosen.blink === "on") face.blinks = 12
    }

    Item {
        anchors.fill: parent
        visible: !face.ringing
        layer.enabled: true
        // With the phone's own rainbow, the icons get its five stripes too.
        layer.effect: Tint {
            look: !face.original ? face.look : face.phone === "rainbow" ? "stripes" : "plain"
            mine: !face.original ? face.ink : (Looks.PHONE[face.phone] || Looks.PHONE.red)[1]
            shift: face.shift
            outer: !face.original && !face.sample
            tall: 11; start: icons.y
        }
        Row {
            id: icons
            anchors.horizontalCenter: parent.horizontalCenter
            y: 130 // under AM/PM
            // Three long counts only fit closer together.
            spacing: String(face.messages).length + String(face.others).length + String(face.calls).length > 5 ? 3 : 8
            Badge { icon: Looks.MISSED; count: face.calls; numbers: String(chosen.numbers); opacity: face.blinks % 2 ? 0 : 1 }
            Badge { icon: Looks.ENVELOPE; count: face.messages; numbers: String(chosen.numbers); opacity: face.blinks % 2 ? 0 : 1 }
            Badge { icon: Looks.APPS; count: face.others; numbers: String(chosen.numbers); opacity: face.blinks % 2 ? 0 : 1 }
            Pixels { visible: face.event; rows: Looks.CALENDAR }
            Pixels { visible: face.alarm && face.privacy; rows: Looks.BELL }
        }
    }

    readonly property string test: Looks.tested(chosen.test)
    Loader {
        anchors.fill: parent
        active: !face.plain && face.test !== "off" && !face.ringing
        sourceComponent: Chart { kind: face.test; mine: face.ink; outer: !face.sample }
    }
}

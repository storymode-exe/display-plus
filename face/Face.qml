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
    property var sample: null // { messages, others, alarm, event } in the app's preview
    property var draft: null  // in the app's preview: choices that aren't set yet, by the names below
    property bool plain    // the preview of the phone's own screen, with nothing added

    readonly property var chosen: draft || ({
        look: look_.value, mine: mine_.value, messages: messages_.value, others: others_.value, alarm: alarm_.value, events: events_.value,
        numbers: numbers_.value, moving: moving_.value, small: small_.value, blink: blink_.value, phoneColor: phone_.value,
        gap: gap_.value, lineLook: lineLook_.value, lineMine: lineMine_.value, effect: effect_.value
    })
    // Until 0.4 "gaps" was a look of its own.
    readonly property string look: chosen.look === "gaps" ? "stripes" : String(chosen.look)
    readonly property bool gap: !plain && (chosen.gap === "on" || chosen.look === "gaps") && !(original && phone === "rainbow")
    readonly property string phone: String(chosen.phoneColor)
    readonly property bool original: plain || look === "original" || Looks.name(look) === ""
    readonly property color ink: look === "mine" ? Looks.hex(chosen.mine, "#00d8a8") : Looks.hex(look, "#ffffff")
    readonly property int messages: plain || chosen.messages === "off" ? 0 : sample ? sample.messages : waiting.item ? waiting.item.messages : 0
    readonly property int others: plain || chosen.others === "off" ? 0 : sample ? sample.others : waiting.item ? waiting.item.others : 0
    readonly property bool alarm: plain || chosen.alarm === "off" ? false : sample ? !!sample.alarm : !!alarms.item && alarms.item.armed
    readonly property bool event: plain || chosen.events === "off" ? false : sample ? !!sample.event : !!events.item && events.item.count > 0
    readonly property bool privacy: !!alarms.item && alarms.item.privacy
    readonly property alias stockStatus: screen.status
    property real shift
    property int blinks // half blinks left

    width: 128; height: 160
    color: "black"
    clip: true

    // The phone's file picks its colors by a setting, and its rainbow cuts dark
    // lines through the letters. For a new color, point that one reader at a
    // name that isn't set, which gives plain red to recolor. The phone's setting
    // itself stays as it is.
    property var reader: null
    readonly property string base: !original && reader ? "red" : phone
    function aim() { if (reader) reader.key = !original ? Looks.KEYS + "none" : draft ? Looks.KEYS + "preview" : Looks.PHONE_COLOR }
    onOriginalChanged: aim()
    onDraftChanged: aim()

    // Clearer small letters: the phone's file draws every segment that could be
    // lit, dimmed, behind each letter, which blurs the small ones. Leave those
    // out, and draw the battery number with thicker strokes.
    readonly property bool clear: !plain && chosen.small === "clear"
    property var gauge: null // the phone's own battery number, while ours stands in
    property var small: []   // the phone's small letters
    property var circuit: null // the phone's drawing of the lines
    function sort(parts) {
        for (var i = 0; i < parts.length; ++i) {
            var part = parts[i]
            if (typeof part.requestPaint === "function") circuit = part
            else if (part.glyphs === undefined || part.ghostColor === undefined) sort(part.children)
            else if (part.glyphs !== "time") small.push(part)
        }
    }
    function sharpen() {
        gauge = null
        for (var i = 0; i < small.length; ++i) {
            var status = small[i].glyphs === "status"
            // Off again: follow the phone's file as before, rather than load it afresh, which is slow.
            small[i].ghostColor = clear ? "transparent" : status || small[i].glyphs === "small" ? Qt.binding(function () { return screen.item.unlitColor })
                                                                                                : Qt.binding(function () { return screen.item.textGhostColor })
            if (status) { small[i].visible = !clear; if (clear) gauge = small[i] }
        }
    }
    onClearChanged: sharpen()

    // The board's lines on their own: another color, or light running through them.
    readonly property color lineInk: chosen.lineLook === "mine" ? Looks.hex(chosen.lineMine, "#ff2020") : Looks.hex(chosen.lineLook, "#ffffff")
    readonly property bool linesOwn: !plain && chosen.lineLook !== "same" && chosen.lineLook !== undefined
    readonly property string effect: plain ? "off" : String(chosen.effect)
    readonly property bool linesApart: !!circuit && (linesOwn || effect === "wake" || effect === "pulse" || effect === "breathe")
    property int since // milliseconds since the light set out
    readonly property bool glowing: lit && linesApart && (effect === "pulse" || effect === "breathe" || effect === "wake" && since < 1000)
    function setOut() { since = 0 }
    onLitChanged: if (lit) setOut()
    onEffectChanged: setOut()
    Timer { interval: 50; repeat: true; running: face.glowing; onTriggered: face.since += 50 }

    readonly property color topInk: !original ? "white" : phone === "rainbow" ? Looks.PHONE.red[1] : (Looks.PHONE[phone] || Looks.PHONE.red)[1]

    ConfigurationValue { id: look_; key: Looks.KEYS + "look"; defaultValue: "original" }
    ConfigurationValue { id: mine_; key: Looks.KEYS + "mine"; defaultValue: "" }
    ConfigurationValue { id: messages_; key: Looks.KEYS + "messages"; defaultValue: "on" }
    ConfigurationValue { id: others_; key: Looks.KEYS + "others"; defaultValue: "on" }
    ConfigurationValue { id: alarm_; key: Looks.KEYS + "alarm"; defaultValue: "on" }
    ConfigurationValue { id: events_; key: Looks.KEYS + "events"; defaultValue: "1" } // days ahead, or off
    ConfigurationValue { id: numbers_; key: Looks.KEYS + "numbers"; defaultValue: "after" }
    ConfigurationValue { id: small_; key: Looks.KEYS + "small"; defaultValue: "original" } // or clear
    ConfigurationValue { id: gap_; key: Looks.KEYS + "gap"; defaultValue: "off" }
    ConfigurationValue { id: lineLook_; key: Looks.KEYS + "lineLook"; defaultValue: "same" }
    ConfigurationValue { id: lineMine_; key: Looks.KEYS + "lineMine"; defaultValue: "" }
    ConfigurationValue { id: effect_; key: Looks.KEYS + "effect"; defaultValue: "off" } // wake, pulse or breathe
    ConfigurationValue { id: moving_; key: Looks.KEYS + "moving"; defaultValue: "off" }
    ConfigurationValue { id: blink_; key: Looks.KEYS + "blink"; defaultValue: "off" }
    ConfigurationValue { id: phone_; key: Looks.PHONE_COLOR; defaultValue: "" }

    // Only while lit, to spare the battery.
    Timer {
        interval: 100; repeat: true
        running: face.lit && chosen.moving === "on" && Looks.moves(face.look)
        onTriggered: face.shift = (face.shift + 0.02) % 1
        onRunningChanged: if (!running) face.shift = 0
    }
    Timer { interval: 400; repeat: true; running: face.lit && face.blinks > 0; onTriggered: --face.blinks }

    Item {
        anchors.fill: parent
        layer.enabled: !face.original || face.gap
        layer.effect: Tint { look: face.original ? "" : face.look; mine: face.ink; peak: Looks.peak(face.base); shift: face.shift; outer: !face.sample; cut: face.gap; ringing: face.ringing }
        Loader {
            id: screen
            anchors.fill: parent
            source: face.stock
            onLoaded: {
                face.reader = null
                for (var i = 0; i < item.resources.length; ++i)
                    if (item.resources[i].key === Looks.PHONE_COLOR) face.reader = item.resources[i]
                face.aim()
                face.small = []
                face.circuit = null
                face.sort(item.children)
                if (face.clear) face.sharpen()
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
        Repeater {
            model: face.gauge ? face.gauge.text.length : 0
            Pixels { x: face.gauge.x + index * 9 + 1; y: 12; ink: face.topInk; rows: Looks.segments(face.gauge.text.charAt(index)) }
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

    // The lines, taken out of the phone's drawing and put back on top.
    Loader {
        anchors.fill: parent
        active: face.linesApart
        sourceComponent: Tint {
            source: ShaderEffectSource { sourceItem: face.circuit; hideSource: true }
            property variant source
            opacity: 0.85 // as the phone's file draws them
            look: face.linesOwn ? "mine" : face.original ? "" : face.look
            mine: face.linesOwn ? face.lineInk : face.ink
            peak: Looks.peak(face.base); shift: face.shift
            outer: !face.sample
            ring: !face.glowing || face.effect === "breathe" ? 1000 : face.effect === "wake" ? face.since * 0.15 : face.since % 2400 / 16
            light: !face.glowing ? Qt.vector3d(1, 1, 0)
                 : face.effect === "breathe" ? Qt.vector3d(1, 0.65 + 0.35 * Math.cos(face.since / 4000 * 2 * Math.PI), 0)
                 : face.effect === "wake" ? Qt.vector3d(0, 1, 1.5) : Qt.vector3d(0.55, 0.55, 1.8)
        }
    }

    // Each on its own, so that a problem with one leaves the clock and the rest working.
    Loader { id: waiting; active: !face.sample; source: "Waiting.qml"; onLoaded: item.lit = Qt.binding(function () { return face.lit }) }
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
            spacing: String(face.messages).length + String(face.others).length > 4 ? 3 : 8
            Badge { icon: Looks.ENVELOPE; count: face.messages; numbers: String(chosen.numbers); opacity: face.blinks % 2 ? 0 : 1 }
            Badge { icon: Looks.APPS; count: face.others; numbers: String(chosen.numbers); opacity: face.blinks % 2 ? 0 : 1 }
            Pixels { visible: face.event; rows: Looks.CALENDAR }
            Pixels { visible: face.alarm && face.privacy; rows: Looks.BELL }
        }
    }
}

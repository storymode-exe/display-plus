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
        numbers: numbers_.value, moving: moving_.value, small: small_.value, blink: blink_.value, phoneColor: phone_.value
    })
    readonly property string look: String(chosen.look)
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
    function sharpen(parts) {
        for (var i = 0; i < parts.length; ++i) {
            var part = parts[i]
            if (part.glyphs === undefined || part.ghostColor === undefined) { sharpen(part.children); continue }
            if (part.glyphs === "time") continue
            part.ghostColor = "transparent"
            if (part.glyphs === "status") { gauge = part; part.visible = false }
        }
    }
    // Changing back loads the phone's file afresh, as it was.
    onClearChanged: {
        if (!screen.item) return
        if (clear) sharpen(screen.item.children)
        else { screen.active = false; screen.active = true }
    }
    readonly property color topInk: !original ? "white" : phone === "rainbow" ? Looks.PHONE.red[1] : (Looks.PHONE[phone] || Looks.PHONE.red)[1]

    ConfigurationValue { id: look_; key: Looks.KEYS + "look"; defaultValue: "original" }
    ConfigurationValue { id: mine_; key: Looks.KEYS + "mine"; defaultValue: "" }
    ConfigurationValue { id: messages_; key: Looks.KEYS + "messages"; defaultValue: "on" }
    ConfigurationValue { id: others_; key: Looks.KEYS + "others"; defaultValue: "on" }
    ConfigurationValue { id: alarm_; key: Looks.KEYS + "alarm"; defaultValue: "on" }
    ConfigurationValue { id: events_; key: Looks.KEYS + "events"; defaultValue: "1" } // days ahead, or off
    ConfigurationValue { id: numbers_; key: Looks.KEYS + "numbers"; defaultValue: "after" }
    ConfigurationValue { id: small_; key: Looks.KEYS + "small"; defaultValue: "original" } // or clear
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
        layer.enabled: !face.original
        layer.effect: Tint { look: face.look; mine: face.ink; peak: Looks.peak(face.base); shift: face.shift; letters: true; ringing: face.ringing }
        Loader {
            id: screen
            anchors.fill: parent
            source: face.stock
            onLoaded: {
                face.reader = null
                for (var i = 0; i < item.resources.length; ++i)
                    if (item.resources[i].key === Looks.PHONE_COLOR) face.reader = item.resources[i]
                face.aim()
                face.gauge = null
                if (face.clear) face.sharpen(item.children)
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
            look: !face.original ? face.look : face.phone === "rainbow" ? "stripes" : ""
            mine: !face.original ? face.ink : (Looks.PHONE[face.phone] || Looks.PHONE.red)[1]
            shift: face.shift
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

// Up and down pick a setting, left and right change it in the preview only. Set,
// the right soft key, puts it on the outer screen; leaving without it changes
// nothing. The preview is the outer screen's own file, given the draft.
import QtQuick 2.6
import Sailfish.Silica 1.0
import Nemo.Configuration 1.0
import "../looks.js" as Looks
import "../version.js" as Version

Page {
    id: page
    property int row: 0
    property string face: "/usr/share/harbour-originalplus/face-" + Version.V + "/Face.qml"
    property string stock: "file://" + Looks.STOCK
    readonly property var keep: ({ look: look, mine: mine, phoneColor: phoneColor, moving: moving, messages: messages, others: others,
                                  alarm: alarm, events: events, numbers: numbers, small: small, blink: blink })
    property var draft: ({})
    property var saved: ({})
    readonly property bool inUse: draft.use === "on"
    readonly property bool dirty: JSON.stringify(draft) !== JSON.stringify(saved)
    readonly property bool showing: status === PageStatus.Active && Qt.application.active
    readonly property var preview: shown.item

    ConfigurationValue { id: view; key: Looks.VIEW; defaultValue: "" }
    ConfigurationValue { id: phoneColor; key: Looks.PHONE_COLOR; defaultValue: "" }
    ConfigurationValue { id: look; key: Looks.KEYS + "look"; defaultValue: "original" }
    ConfigurationValue { id: mine; key: Looks.KEYS + "mine"; defaultValue: "" }
    ConfigurationValue { id: messages; key: Looks.KEYS + "messages"; defaultValue: "on" }
    ConfigurationValue { id: others; key: Looks.KEYS + "others"; defaultValue: "on" }
    ConfigurationValue { id: alarm; key: Looks.KEYS + "alarm"; defaultValue: "on" }
    ConfigurationValue { id: events; key: Looks.KEYS + "events"; defaultValue: "1" }
    ConfigurationValue { id: numbers; key: Looks.KEYS + "numbers"; defaultValue: "after" }
    ConfigurationValue { id: small; key: Looks.KEYS + "small"; defaultValue: "original" }
    ConfigurationValue { id: moving; key: Looks.KEYS + "moving"; defaultValue: "off" }
    ConfigurationValue { id: blink; key: Looks.KEYS + "blink"; defaultValue: "off" }

    ConfigurationValue { id: previewColor; key: Looks.KEYS + "preview"; defaultValue: "" } // the draft's phone color, for the preview
    onDraftChanged: if (draft.phoneColor !== undefined) previewColor.value = draft.phoneColor

    function put(id, v) { var n = {}; for (var k in draft) n[k] = draft[k]; n[id] = v; draft = n }
    function read() {
        var d = { use: String(view.value).indexOf("/harbour-originalplus/") >= 0 ? "on" : "off" }
        for (var k in keep) d[k] = String(keep[k].value)
        saved = d
        draft = d
        readMine()
    }
    function set() {
        if (!dirty) return
        for (var k in keep) if (draft[k] !== saved[k]) keep[k].value = draft[k]
        // Last, so that the screen comes up with everything already chosen.
        if (draft.use !== saved.use) view.value = inUse ? face : Looks.STOCK
        saved = draft
    }
    SoftKeys.right: SoftKeyAction { text: "Set"; enabled: page.dirty; onTriggered: page.set() }

    // My color, as hue 0-35 (tens of degrees), strength and brightness 0-10.
    property int hue: 16
    property int strength: 10
    property int bright: 9
    function hex2(v) { var s = Math.round(v * 255).toString(16); return s.length < 2 ? "0" + s : s }
    function storeMine() {
        var c = Qt.hsva(hue / 36, strength / 10, bright / 10, 1)
        put("mine", "#" + hex2(c.r) + hex2(c.g) + hex2(c.b))
    }
    function readMine() {
        var h = Looks.hex(draft.mine, "")
        if (h === "") return
        var r = parseInt(h.substr(1, 2), 16) / 255, g = parseInt(h.substr(3, 2), 16) / 255, b = parseInt(h.substr(5, 2), 16) / 255
        var hi = Math.max(r, g, b), d = hi - Math.min(r, g, b), a = 0
        if (d > 0) a = hi === r ? ((g - b) / d + 6) % 6 : hi === g ? (b - r) / d + 2 : (r - g) / d + 4
        if (d > 0) hue = Math.round(a * 6) % 36
        strength = hi > 0 ? Math.round(d / hi * 10) : 0
        bright = Math.max(2, Math.round(hi * 10))
    }
    // An update replaces the files under an app that is still open, which then goes
    // on showing the old one. Notice on coming back, and close, ready to be opened again.
    property url versionFile: Qt.resolvedUrl("../version.js")
    property bool outdated
    function checkVersion() {
        var x = new XMLHttpRequest()
        x.onreadystatechange = function () {
            var m = x.readyState === XMLHttpRequest.DONE ? /V = "([^"]+)"/.exec(x.responseText) : null
            if (m && m[1] !== Version.V) { page.outdated = true; Qt.quit() }
        }
        x.open("GET", versionFile)
        x.send()
    }
    Connections { target: Qt.application; onActiveChanged: if (Qt.application.active) page.checkVersion() }
    Component.onCompleted: read()

    readonly property var onOff: [["on", "On"], ["off", "Off"]]
    readonly property var phoneColors: Object.keys(Looks.PHONE).map(function (k) { return [k, Looks.PHONE[k][0]] })
    readonly property var rows: {
        var l = draft.look, out = [
            { id: "use", name: "Outer screen", values: [["off", "Default face"], ["on", "Original Plus"]] }
        ]
        // The phone's own screen has only its own color to choose.
        if (!inUse) return out.concat({ id: "phoneColor", name: "Color", values: phoneColors })
        out.push({ id: "look", name: "Color", values: Looks.LOOKS })
        if (l === "original") out.push({ id: "phoneColor", sub: true, name: "Phone's color", values: phoneColors })
        if (l === "mine") out.push({ id: "hue", sub: true, name: "Hue", from: 0, to: 35 },
                                   { id: "strength", sub: true, name: "Strength", from: 0, to: 10 },
                                   { id: "bright", sub: true, name: "Brightness", from: 2, to: 10 })
        if (Looks.moves(l)) out.push({ id: "moving", sub: true, name: "Moving colors", values: onOff })
        out.push({ id: "messages", name: "Message icon", values: onOff },
                 { id: "others", name: "Other apps icon", values: onOff },
                 { id: "events", name: "Calendar icon", values: [["1", "Event today"], ["7", "Next 7 days"], ["30", "Next 30 days"], ["off", "Off"]] },
                 { id: "alarm", name: "Alarm bell", values: onOff },
                 { id: "numbers", name: "Icon numbers", values: [["after", "After the icon"], ["before", "Before the icon"], ["off", "Off"]] },
                 { id: "small", name: "Small text", values: [["original", "Original"], ["clear", "Clearer"]] },
                 { id: "blink", name: "Blink new icons", values: onOff })
        return out
    }
    function indexOf(r) {
        var v = draft[r.id]
        for (var i = 0; i < r.values.length; ++i) if (r.values[i][0] === v) return i
        return -1
    }
    function label(r) {
        if (r.values) { var i = indexOf(r); return i < 0 ? "Not set" : r.values[i][1] }
        return r.id === "hue" ? page.hue * 10 + "°" : page[r.id] * 10 + "%"
    }
    function change(i, by) {
        var r = rows[i]
        if (!r) return
        row = i
        if (!r.values) {
            var n = page[r.id] + by
            page[r.id] = r.id === "hue" ? (n + 36) % 36 : Math.max(r.from, Math.min(r.to, n))
            storeMine()
            return
        }
        var at = indexOf(r), next = r.values[at < 0 ? 0 : (at + by + r.values.length) % r.values.length][0]
        put(r.id, next)
        if (r.id === "look" && next === "mine" && Looks.hex(draft.mine, "") === "") storeMine()
    }
    onStatusChanged: if (status === PageStatus.Active) keys.forceActiveFocus()

    Item {
        id: keys
        focus: true
        Keys.onPressed: {
            if (event.key === Qt.Key_Up) page.row = Math.max(0, page.row - 1)
            else if (event.key === Qt.Key_Down) page.row = Math.min(page.rows.length - 1, page.row + 1)
            else if (event.key === Qt.Key_Left) page.change(page.row, -1)
            else if (event.key === Qt.Key_Right || event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Select) page.change(page.row, 1)
            else return
            event.accepted = true
        }
    }

    Item {
        id: top
        width: parent.width; height: 256
        Label {
            anchors { right: parent.right; rightMargin: Theme.paddingLarge / 2; bottom: parent.bottom }
            font.pixelSize: Theme.fontSizeSmall * 0.75; color: Theme.secondaryColor
            text: Version.V.split("-")[0]
        }
        Item {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 8; width: 192; height: 240
            Rectangle { anchors.fill: parent; anchors.margins: -1; color: "black"; border.color: Theme.secondaryHighlightColor }
            Loader {
                id: shown
                width: 128; height: 160
                scale: 1.5; transformOrigin: Item.TopLeft
                active: Qt.application.active // built afresh on each return to the app
                source: "file://" + page.face
                onLoaded: {
                    item.sample = { messages: 3, others: 1, alarm: true, event: true }
                    item.draft = Qt.binding(function () { return page.draft })
                    item.stock = page.stock
                    item.plain = Qt.binding(function () { return !page.inUse })
                    item.lit = Qt.binding(function () { return page.showing })
                }
            }
        }
    }

    SilicaFlickable {
        id: flick
        anchors { top: top.bottom; left: parent.left; right: parent.right; bottom: parent.bottom }
        clip: true
        contentHeight: list.height
        function reveal() {
            var y = page.row * Theme.itemSizeExtraSmall, h = Theme.itemSizeExtraSmall
            contentY = Math.max(0, Math.min(Math.max(Math.min(contentY, y), y + h - height), Math.max(0, list.height - height)))
        }
        Connections { target: page; onRowChanged: flick.reveal() }
        VerticalScrollDecorator {}
        Column {
            id: list
            width: parent.width
            Repeater {
                model: page.rows.length
                BackgroundItem {
                    id: line
                    readonly property var r: page.rows[index] || page.rows[0]
                    width: list.width; height: Theme.itemSizeExtraSmall
                    highlighted: down || page.row === index
                    onClicked: page.change(index, 1)
                    Label {
                        id: name
                        x: Theme.horizontalPageMargin + (line.r.sub ? Theme.paddingLarge : 0)
                        anchors.verticalCenter: parent.verticalCenter
                        font.pixelSize: Theme.fontSizeSmall
                        color: line.highlighted ? Theme.highlightColor : Theme.primaryColor
                        text: line.r.name
                    }
                    Label {
                        anchors { right: parent.right; rightMargin: Theme.horizontalPageMargin; verticalCenter: parent.verticalCenter }
                        font.pixelSize: Theme.fontSizeSmall
                        color: line.highlighted ? Theme.secondaryHighlightColor : Theme.secondaryColor
                        text: "‹ " + page.label(line.r) + " ›"
                    }
                }
            }
        }
    }
}

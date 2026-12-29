// Up and down pick a setting, left and right change it in the preview only. Set,
// the right soft key, puts it on the outer screen; leaving without it changes
// nothing. By touch, the big arrows do the same. The preview is the outer screen's own file, given the draft.
import QtQuick 2.6
import Sailfish.Silica 1.0
import Nemo.Configuration 1.0
import "../looks.js" as Looks
import "../version.js" as Version

Page {
    id: page
    property int row: 0
    readonly property int rowHeight: Math.max(84, Theme.itemSizeExtraSmall)
    property string face: "/usr/share/harbour-displayplus/face-" + Version.V + "/Face.qml"
    property string stock: "file://" + Looks.STOCK
    readonly property var keep: ({ look: look, mine: mine, phoneColor: phoneColor, moving: moving, messages: messages, calls: calls, others: others,
                                  alarm: alarm, events: events, numbers: numbers, small: small, blink: blink,
                                  gap: gap, lineLook: lineLook, lineMine: lineMine, effect: effect, test: test, call: call, music: music, musicUnder: musicUnder, musicShow: musicShow, musicStay: musicStay, charge: charge })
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
    ConfigurationValue { id: calls; key: Looks.KEYS + "calls"; defaultValue: "on" }
    ConfigurationValue { id: others; key: Looks.KEYS + "others"; defaultValue: "on" }
    ConfigurationValue { id: alarm; key: Looks.KEYS + "alarm"; defaultValue: "on" }
    ConfigurationValue { id: events; key: Looks.KEYS + "events"; defaultValue: "1" }
    ConfigurationValue { id: numbers; key: Looks.KEYS + "numbers"; defaultValue: "after" }
    ConfigurationValue { id: small; key: Looks.KEYS + "small"; defaultValue: "original" }
    ConfigurationValue { id: gap; key: Looks.KEYS + "gap"; defaultValue: "off" }
    ConfigurationValue { id: lineLook; key: Looks.KEYS + "lineLook"; defaultValue: "same" }
    ConfigurationValue { id: lineMine; key: Looks.KEYS + "lineMine"; defaultValue: "" }
    ConfigurationValue { id: effect; key: Looks.KEYS + "effect"; defaultValue: "off" }
    ConfigurationValue { id: test; key: Looks.KEYS + "test"; defaultValue: "off" }
    ConfigurationValue { id: saves; key: Looks.KEYS + "saved"; defaultValue: "" } // the person's saved colors, with spaces between
    ConfigurationValue { id: call; key: Looks.KEYS + "call"; defaultValue: "on" }
    ConfigurationValue { id: music; key: Looks.KEYS + "music"; defaultValue: "off" }
    ConfigurationValue { id: musicUnder; key: Looks.KEYS + "musicUnder"; defaultValue: "artist" }
    ConfigurationValue { id: musicShow; key: Looks.KEYS + "musicShow"; defaultValue: "left" }
    ConfigurationValue { id: musicStay; key: Looks.KEYS + "musicStay"; defaultValue: "off" }
    ConfigurationValue { id: charge; key: Looks.KEYS + "charge"; defaultValue: "bolt" }
    ConfigurationValue { id: moving; key: Looks.KEYS + "moving"; defaultValue: "off" }
    ConfigurationValue { id: blink; key: Looks.KEYS + "blink"; defaultValue: "off" }

    ConfigurationValue { id: previewColor; key: Looks.KEYS + "preview"; defaultValue: "" } // the draft's phone color, for the preview
    // Written only when it changes: every write goes to the phone's settings service.
    onDraftChanged: if (draft.phoneColor !== undefined && previewColor.value !== draft.phoneColor) previewColor.value = draft.phoneColor

    function put(id, v) { var n = {}; for (var k in draft) n[k] = draft[k]; n[id] = v; draft = n }
    function read() {
        var d = { use: String(view.value).indexOf("/harbour-displayplus/") >= 0 ? "on" : "off" }
        for (var k in keep) d[k] = String(keep[k].value)
        saved = d
        // From earlier versions.
        if (d.look !== Looks.now(d.look) || d.lineLook !== Looks.now(d.lineLook)) {
            d = JSON.parse(JSON.stringify(d))
            if (d.look === "gaps") d.gap = "on"
            if (Looks.hex(d.look, "") !== "") d.mine = Looks.full(d.look, "")
            if (Looks.hex(d.lineLook, "") !== "") d.lineMine = Looks.full(d.lineLook, "")
            d.look = Looks.now(d.look)
            d.lineLook = Looks.now(d.lineLook)
        }
        if (d.test !== Looks.tested(d.test)) { d = JSON.parse(JSON.stringify(d)); d.test = Looks.tested(d.test) }
        draft = d
        readMine("mine")
        readMine("lineMine")
    }
    function set() {
        if (!dirty) return
        for (var k in keep) if (draft[k] !== saved[k]) keep[k].value = draft[k]
        // Last, so that the screen comes up with everything already chosen.
        if (draft.use !== saved.use) view.value = inUse ? face : Looks.STOCK
        saved = draft
    }
    SoftKeys.right: SoftKeyAction { text: "Set"; enabled: page.dirty; onTriggered: page.set() }

    // My colors, each as hue 0-71 (fives of degrees) and strength 0-10.
    property var mix: ({ mine: [34, 10], lineMine: [0, 10] })
    function setPart(which, part, v) {
        var m = { mine: mix.mine.slice(), lineMine: mix.lineMine.slice() }
        m[which][part] = v
        mix = m
    }
    function hex2(v) { var s = Math.round(v * 255).toString(16); return s.length < 2 ? "0" + s : s }
    function storeMine(which) {
        var m = mix[which], c = Qt.hsva(m[0] / 72, m[1] / 10, 1, 1)
        put(which, "#" + hex2(c.r) + hex2(c.g) + hex2(c.b))
    }
    function readMine(which) {
        var h = Looks.hex(draft[which], "")
        if (h === "") return
        var r = parseInt(h.substr(1, 2), 16) / 255, g = parseInt(h.substr(3, 2), 16) / 255, b = parseInt(h.substr(5, 2), 16) / 255
        var hi = Math.max(r, g, b), d = hi - Math.min(r, g, b), a = 0
        if (d > 0) a = hi === r ? ((g - b) / d + 6) % 6 : hi === g ? (b - r) / d + 2 : (r - g) / d + 4
        if (d > 0) setPart(which, 0, Math.round(a * 12) % 72)
        setPart(which, 1, hi > 0 ? Math.round(d / hi * 10) : 0)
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
    // Saved colors are kept at once: they don't change the outer screen, so they don't wait for Set.
    readonly property var savedColors: String(saves.value).split(" ").filter(function (c) { return Looks.hex(c, "") !== "" })
    function isSaved(which) { return savedColors.indexOf(draft[which]) >= 0 }
    function toggleSaved(which) {
        var c = draft[which]
        saves.value = (isSaved(which) ? savedColors.filter(function (s) { return s !== c }) : savedColors.concat(c)).join(" ")
    }
    function pickSaved(which, by) {
        var n = savedColors.length, at = savedColors.indexOf(draft[which])
        put(which, savedColors[at < 0 ? (by > 0 ? 0 : n - 1) : (at + by + n) % n])
        readMine(which)
    }
    function mixer(which) {
        var line = which === "lineMine" ? "Line " : "", n = line ? ["Line hue", "Line strength"] : ["Hue", "Strength"]
        var out = n.map(function (name, i) { return { id: which + i, name: name, mix: which, part: i, from: 0, to: i === 0 ? 71 : 10, of: which } })
        if (savedColors.length) out.push({ id: which + "Saved", name: line + (line ? "saved color" : "Saved color"), of: which, pick: true })
        return out.concat({ id: which + "Save", name: line ? "Line color" : "Color", of: which, act: true })
    }
    readonly property var rows: {
        var l = draft.look, out = [
            { id: "use", name: "Outer screen", values: [["off", "Default face"], ["on", "Display+"]] }
        ]
        // The phone's own screen has only its own color to choose.
        if (!inUse) return out.concat({ id: "phoneColor", name: "Color", values: phoneColors })
        out.push({ id: "look", name: "Color", values: Looks.LOOKS })
        if (l === "original") out.push({ id: "phoneColor", sub: true, name: "Phone's color", values: phoneColors })
        if (l === "mine") out = out.concat(mixer("mine"))
        // The phone's own rainbow always has its gaps.
        if (l !== "original" || draft.phoneColor !== "rainbow") out.push({ id: "gap", name: "Gaps in the numbers", values: onOff })
        if (Looks.moves(l)) out.push({ id: "moving", name: "Moving colors", values: [["on", "On"], ["off", "Off"], ["reverse", "Reverse"]] })
        out.push({ id: "lineLook", name: "Line color", values: Looks.LINES })
        if (draft.lineLook === "mine") out = out.concat(mixer("lineMine"))
        out.push({ id: "effect", name: "Line effect", values: [["off", "Off"], ["wake", "Pulse when lit"], ["pulse", "Keep pulsing"], ["breathe", "Breathing"]] })
        out.push({ id: "messages", name: "Message icon", values: onOff },
                 { id: "calls", name: "Missed call icon", values: onOff },
                 { id: "others", name: "Other apps icon", values: onOff },
                 { id: "events", name: "Calendar icon", values: [["1", "Event today"], ["7", "Next 7 days"], ["30", "Next 30 days"], ["off", "Off"]] },
                 { id: "alarm", name: "Alarm bell", values: onOff },
                 { id: "charge", name: "While charging", values: [["bolt", "Lightning bolt"], ["bars", "Moving bars"], ["off", "Original"]] },
                 { id: "numbers", name: "Icon numbers", values: [["after", "After the icon"], ["before", "Before the icon"], ["off", "Off"]] },
                 { id: "small", name: "Clearer text", values: [["original", "Off"], ["clear", "Small text"], ["all", "Everything"]] },
                 { id: "blink", name: "Blink new icons", values: onOff },
                 { id: "call", name: "Call screen", values: [["on", "Name and number"], ["off", "Original"]] },
                 { id: "music", name: "Music screen", values: onOff })
        if (draft.music === "on") out.push({ id: "musicUnder", name: "Under the title", values: [["artist", "Artist"], ["album", "Album"], ["both", "Artist and album"]] },
                                           { id: "musicShow", name: "Music time", values: [["left", "Time left"], ["played", "Time played"], ["bars", "Moving bars"]] },
                                           { id: "musicStay", name: "Stay lit during music", values: onOff })
        out.push({ id: "test", name: "Color test", values: Looks.TESTS })
        return out
    }
    // The preview shows what the picked row is about: a call, music or else the clock.
    readonly property string scene: !rows[row] ? "" : rows[row].id === "call" ? "call" : /^music/.test(rows[row].id) ? "music" : rows[row].id === "charge" ? "charge" : ""
    function indexOf(r) {
        var v = draft[r.id]
        for (var i = 0; i < r.values.length; ++i) if (r.values[i][0] === v) return i
        return -1
    }
    function label(r) {
        if (r.pick) { var k = savedColors.indexOf(draft[r.of]); return k < 0 ? savedColors.length + " saved" : k + 1 + " of " + savedColors.length }
        if (r.values) { var i = indexOf(r); return i < 0 ? "Not set" : r.values[i][1] }
        if (r.act) return isSaved(r.of) ? "Remove from saved" : "Save this color"
        return r.part === 0 ? mix[r.mix][0] * 5 + "°" : mix[r.mix][1] * 10 + "%"
    }
    function change(i, by) {
        var r = rows[i]
        if (!r) return
        row = i
        if (r.act) { toggleSaved(r.of); return }
        if (r.pick) { pickSaved(r.of, by); return }
        if (!r.values) {
            var n = mix[r.mix][r.part] + by
            setPart(r.mix, r.part, r.part === 0 ? (n + 72) % 72 : Math.max(r.from, Math.min(r.to, n)))
            storeMine(r.mix)
            return
        }
        var at = indexOf(r), next = r.values[at < 0 ? 0 : (at + by + r.values.length) % r.values.length][0]
        put(r.id, next)
        if (r.id === "look" && next === "mine" && Looks.hex(draft.mine, "") === "") storeMine("mine")
        if (r.id === "lineLook" && next === "mine" && Looks.hex(draft.lineMine, "") === "") storeMine("lineMine")
    }
    function help() { if (status === PageStatus.Active) pageStack.push(Qt.resolvedUrl("HelpPage.qml"), { at: rows[row] ? rows[row].id : "" }) }
    onStatusChanged: if (status === PageStatus.Active) keys.forceActiveFocus()

    Item {
        id: keys
        focus: true
        Keys.onPressed: {
            if (event.key === Qt.Key_Up) page.row = Math.max(0, page.row - 1)
            else if (event.key === Qt.Key_Down) page.row = Math.min(page.rows.length - 1, page.row + 1)
            else if (event.key === Qt.Key_Left) page.change(page.row, -1)
            else if (event.key === Qt.Key_Right || event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Select) page.change(page.row, 1)
            else if (event.key === Qt.Key_Asterisk) page.help()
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
        MouseArea {
            id: ask
            objectName: "ask"
            anchors.right: parent.right
            width: 120; height: 120
            onClicked: page.help()
            Rectangle {
                id: ring
                anchors { right: parent.right; rightMargin: Theme.paddingLarge / 2; top: parent.top; topMargin: 12 }
                width: 56; height: 56; radius: 28
                color: ask.pressed ? Theme.secondaryHighlightColor : "transparent"
                border.width: 2; border.color: Theme.highlightColor
                Label { anchors.centerIn: parent; font.pixelSize: Theme.fontSizeSmall * 1.4; color: Theme.highlightColor; text: "?" }
            }
            Label {
                anchors { horizontalCenter: ring.horizontalCenter; top: ring.bottom; topMargin: 2 }
                font.pixelSize: Theme.fontSizeSmall * 0.75; color: Theme.secondaryColor
                text: "* key"
            }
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
                    item.sample = Qt.binding(function () { return { messages: 3, calls: 1, others: 1, alarm: true, event: true, charging: page.scene === "charge", track: page.scene !== "music" ? null
                        : { title: "Blue Danube", artist: "J. Strauss", album: "Waltzes", length: 583, elapsed: 214, going: true } } })
                    item.callerName = "Jane Doe"; item.callerNumber = "555-0100"
                    item.ringing = Qt.binding(function () { return page.scene === "call" })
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
            var y = page.row * page.rowHeight, h = page.rowHeight
            contentY = Math.max(0, Math.min(Math.max(Math.min(contentY, y), y + h - height), Math.max(0, list.height - height)))
        }
        Connections { target: page; onRowChanged: flick.reveal() }
        VerticalScrollDecorator {}
        Column {
            id: list
            width: parent.width
            Repeater {
                // As many as there can be, the rest hidden: a tap that changes how many rows
                // there are must not take away the row being tapped.
                model: 31
                BackgroundItem {
                    id: line
                    readonly property var r: page.rows[index] || page.rows[0]
                    width: list.width; height: page.rowHeight
                    visible: index < page.rows.length
                    highlighted: down || page.row === index
                    onClicked: if (r.act) page.change(index, 1); else page.row = index
                    Rectangle {
                        anchors { right: words.left; rightMargin: 12; verticalCenter: parent.verticalCenter }
                        visible: !!line.r.of && (!!line.r.act || !!line.r.pick)
                        width: 28; height: 28; radius: 14
                        color: line.r.of ? Looks.full(page.draft[line.r.of], "#ffffff") : "black"
                    }
                    Column {
                        id: words
                        anchors.centerIn: parent
                        Label {
                            anchors.horizontalCenter: parent.horizontalCenter
                            font.pixelSize: Theme.fontSizeSmall * 0.8
                            color: line.highlighted ? Theme.secondaryHighlightColor : Theme.secondaryColor
                            text: line.r.name
                        }
                        Label {
                            anchors.horizontalCenter: parent.horizontalCenter
                            font.pixelSize: Theme.fontSizeSmall * 1.15
                            color: line.highlighted ? Theme.highlightColor : Theme.primaryColor
                            text: page.label(line.r)
                        }
                    }
                    Repeater {
                        model: [-1, 1]
                        MouseArea {
                            objectName: "arrow" + index
                            visible: !line.r.act
                            x: modelData < 0 ? 0 : line.width - width
                            width: 104; height: line.height
                            onClicked: page.change(line.where, modelData)
                            Timer { interval: 180; repeat: true; running: parent.held; triggeredOnStart: true; onTriggered: page.change(line.where, modelData) }
                            property bool held
                            onPressAndHold: held = true
                            onReleased: held = false
                            onCanceled: held = false
                            Rectangle {
                                anchors.fill: parent; anchors.margins: 6; radius: 10
                                color: Theme.primaryColor; opacity: parent.pressed ? 0.35 : 0.1
                            }
                            Label {
                                anchors.centerIn: parent; font.pixelSize: Theme.fontSizeSmall * 2
                                color: line.highlighted ? Theme.highlightColor : Theme.primaryColor
                                text: modelData < 0 ? "‹" : "›"
                            }
                        }
                    }
                    readonly property int where: index
                }
            }
        }
    }
}

import QtQuick 2.6
import "looks.js" as Looks

// A line of words in the phone's lettering, scrolling when it is too long. The
// lettering only has plain letters, so other alphabets come in the phone's usual font.
Item {
    id: line
    property string text
    property bool small
    property Component glyph
    property string family
    property int tick
    readonly property var form: small ? ({ step: 9, height: 14, size: 13, yScale: 1.37, x: 0, y: -1 }) : ({ step: 13, height: 15, size: 22, yScale: 14 / 13.2, x: 0, y: -3 })
    readonly property int most: Math.floor(126 / form.step)
    readonly property bool plain: !!glyph && /^[\x20-\x7e]*$/.test(text)
    readonly property bool over: text.length > most
    readonly property string shown: Looks.passing(text, most, tick)
    width: 128; height: form.height

    QtObject {
        id: part
        readonly property string glyphs: line.small ? "status" : "date"
        readonly property var _face: line.form
        readonly property int cells: Math.min(line.text.length, line.most)
        readonly property string _shown: line.shown.toUpperCase()
        readonly property bool visible: line.plain && line.text !== ""
        readonly property int width: Math.max(1, cells * line.form.step)
        readonly property int height: line.form.height
    }
    Written { anchors.horizontalCenter: parent.horizontalCenter; part: part; glyph: line.glyph; family: line.family }
    Text {
        visible: !line.plain
        width: Math.min(implicitWidth, 126); anchors.centerIn: parent; clip: true
        color: "white"; font.pixelSize: line.small ? 12 : 15; font.bold: !line.small
        text: line.shown
    }
}

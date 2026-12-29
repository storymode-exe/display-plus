import QtQuick 2.6
import "looks.js" as Looks

// Who is calling, in place of the phone's two lines: the name with the number
// under it, or the number alone, large, when there is no name.
Item {
    id: caller
    property string name
    property string number
    property int tick
    property Component glyph
    property string family
    readonly property var lines: Looks.caller(name, number)
    readonly property bool scrolls: first.over || second.over
    width: 128; height: 58
    Line { id: first; y: 8; text: caller.lines[0]; tick: caller.tick; glyph: caller.glyph; family: caller.family }
    Line { id: second; y: 28; small: caller.name !== ""; text: caller.lines[1]; tick: caller.tick; glyph: caller.glyph; family: caller.family }
}

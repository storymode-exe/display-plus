import QtQuick 2.6
import "looks.js" as Looks

// Pixel art, drawn dot for dot.
Item {
    id: art
    property var rows: []
    property color ink: "white"
    readonly property var runs: Looks.runs(rows)
    width: rows.length ? rows[0].length : 0
    height: rows.length
    Repeater {
        model: art.runs.length
        Rectangle {
            readonly property var r: art.runs[index] || [0, 0, 0]
            x: r[0]; y: r[1]; width: r[2]; height: 1; color: art.ink
        }
    }
}

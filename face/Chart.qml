import QtQuick 2.6
import "looks.js" as Looks

// The color test: squares sent just as they are, to see what the screen makes of
// them. A red, B green, C blue, D orange by its green, E pink by its blue, F purple by its red.
Rectangle {
    id: chart
    color: "black"
    readonly property var even: [32, 64, 96, 128, 160, 192, 224, 255]
    readonly property var low: [8, 16, 20, 24, 40, 80, 160, 255]
    readonly property var lines: [
        { name: "A", steps: even, of: function (v) { return [v, 0, 0] } },
        { name: "B", steps: even, of: function (v) { return [0, v, 0] } },
        { name: "C", steps: low, of: function (v) { return [0, 0, v] } },
        { name: "D", steps: [16, 32, 48, 64, 88, 112, 144, 176], of: function (v) { return [255, v, 0] } },
        { name: "E", steps: low, of: function (v) { return [255, 0, v] } },
        { name: "F", steps: even, of: function (v) { return [v, 0, 255] } }
    ]
    Repeater { model: 8; Pixels { x: 14 + index * 14; y: 4; rows: Looks.digits(index + 1) } }
    Repeater {
        model: chart.lines.length
        Item {
            readonly property var line: chart.lines[index]
            id: strip
            y: 15 + index * 24
            Pixels { x: 1; y: 5; rows: Looks.segments(strip.line.name) }
            Repeater {
                model: strip.line.steps.length
                Rectangle {
                    readonly property var c: strip.line.of(strip.line.steps[index])
                    x: 11 + index * 14; width: 12; height: 21
                    color: Qt.rgba(c[0] / 255, c[1] / 255, c[2] / 255, 1)
                }
            }
        }
    }
}

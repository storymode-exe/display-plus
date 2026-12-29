import QtQuick 2.6
import "looks.js" as Looks

// The color test: what My color looks like at each hue, numbered as in the app's Hue row,
// or at each strength of the hue that is chosen now.
Rectangle {
    id: chart
    property string kind
    property color mine
    property bool outer
    readonly property bool strengths: kind === "strength"
    readonly property var steps: {
        var out = [], i
        if (strengths) for (i = 10; i > 0; --i) out.push(i * 10)
        else for (i = 0; i < 24; ++i) out.push(kind === "warm" ? (300 + i * 5) % 360 : kind === "cool" ? 60 + i * 10 : i * 15)
        return out
    }
    readonly property int columns: strengths ? 2 : 4
    readonly property int rows: steps.length / columns
    color: "black"
    Repeater {
        model: chart.steps.length
        Rectangle {
            readonly property int n: chart.steps[index]
            readonly property string own: String(chart.strengths ? Qt.hsva(Math.max(0, chart.mine.hsvHue), n / 100, 1, 1) : Qt.hsva(n / 360, 1, 1, 1))
            readonly property var c: Looks.sent(own)
            x: 1 + index % chart.columns * width; y: 2 + Math.floor(index / chart.columns) * height
            width: 126 / chart.columns; height: Math.floor(156 / chart.rows)
            border.color: "black"; border.width: 1
            color: chart.outer ? Qt.rgba(c[0], c[1], c[2], 1) : own
            Pixels {
                x: Math.round((parent.width - width) / 2); y: Math.round((parent.height - height) / 2)
                rows: Looks.number(String(parent.n))
                ink: parent.color.r * 0.3 + parent.color.g * 0.6 + parent.color.b * 0.1 > 0.3 ? "black" : "white"
            }
        }
    }
}

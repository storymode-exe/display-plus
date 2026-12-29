import QtQuick 2.6
import "looks.js" as Looks

// While the phone charges, over the battery that the phone's file draws: bars
// that fill up, a lightning bolt, or both.
Item {
    id: charging
    property bool bars
    property bool bolt
    property bool lit
    property bool example // the app's preview: a full battery moves too
    property int level    // percent
    property color ink
    property color dim
    property real faint   // how much of the dim color
    readonly property int full: Math.min(4, Math.max(0, Math.floor((level + 24) / 25)))
    // From the bars that are truly full up to four, and again. A battery at 100% stays still.
    readonly property int from: example ? Math.min(full, 2) : full
    readonly property bool moves: visible && bars && (example || level < 100)
    readonly property int least: Math.min(from, 3)
    property int step
    readonly property int shown: moves ? least + step % (5 - least) : full
    onMovesChanged: step = 0
    onLeastChanged: step = 0
    Timer { interval: 600; repeat: true; running: charging.lit && charging.moves; onTriggered: ++charging.step }
    width: 23; height: 14

    Rectangle { visible: charging.bars; x: 1; y: 1; width: 21; height: 12; color: "black" }
    Repeater {
        model: charging.bars ? 4 : 0
        Rectangle {
            readonly property bool on: index < charging.shown
            x: 2.5 + index * 5; y: 3; width: 3; height: 8 // as the phone's file has them
            color: on ? charging.ink : charging.dim
            opacity: on ? 1 : charging.faint
        }
    }
    // The bolt, with a dark edge so that it stands out from the bars.
    Repeater {
        model: charging.bolt ? [[-1, 0], [1, 0], [0, -1], [0, 1], [-1, -1], [1, 1], [1, -1], [-1, 1]] : []
        Pixels { x: 8 + modelData[0]; y: modelData[1]; rows: Looks.BOLT; ink: "black" }
    }
    Pixels { visible: charging.bolt; x: 8; y: 0; rows: Looks.BOLT; ink: charging.ink }
}

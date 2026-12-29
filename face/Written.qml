import QtQuick 2.6
import "looks.js" as Looks

// What one of the phone's texts says, in our thicker letters.
Item {
    id: written
    property var part: null
    property int step
    property color ink: "white"
    visible: !!part && part.visible
    Repeater {
        model: written.part ? written.part.text.length : 0
        Pixels { x: index * written.step; ink: written.ink; rows: Looks.segments(written.part.text.charAt(index)) }
    }
}

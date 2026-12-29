import QtQuick 2.6
import "looks.js" as Looks

// An icon with its count.
Row {
    id: badge
    property var icon
    property int count
    property string numbers: "after" // before, after or off
    spacing: 3
    layoutDirection: numbers === "before" ? Qt.RightToLeft : Qt.LeftToRight
    visible: count > 0
    Pixels { rows: badge.icon }
    Pixels { visible: badge.numbers !== "off"; y: 2; rows: Looks.digits(badge.count) }
}

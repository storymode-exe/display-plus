import QtQuick 2.6
import QtQml 2.2
import com.jolla.lipstick 0.1
import "looks.js" as Looks

// Counts the notifications that are waiting, from the home screen's own list.
// Opens none of them and keeps nothing. Only loads inside the home screen.
Item {
    id: waiting
    property bool lit
    property int messages
    property int others
    property int calls // missed
    signal arrived
    onLitChanged: if (lit) later.restart() // in case a change went unnoticed

    function count() {
        var m = 0, o = 0, c = 0
        for (var i = 0; i < notes.count; ++i) {
            var entry = notes.objectAt(i), n = entry ? entry.note : null
            // Not passing pop-ups, nor ones that can't be cleared, such as "USB connected".
            if (!n || n.isTransient || /\.preview$/.test(n.category) || !n.userRemovable) continue
            var k = Math.max(1, n.itemCount || 1)
            if (Looks.isMissedCall(String(n.category || ""), String(n.appIcon || ""))) c += k
            else if (Looks.isMessage(String(n.category || ""), String(n.appIcon || ""), String((n.hints || {})["x-nemo-feedback"] || ""))) m += k; else o += k
        }
        var more = m > messages || o > others || c > calls
        messages = m
        others = o
        calls = c
        if (more) arrived()
    }

    JollaNotificationListModel {
        id: list
        filters: [ { "property": "category", "comparator": "!match", "value": "^x-nemo.system-update" } ]
    }
    Instantiator {
        id: notes
        model: list
        delegate: QtObject {
            readonly property QtObject note: modelData
            readonly property string stamp: note ? note.category + note.appIcon + note.itemCount + note.timestamp : ""
            onStampChanged: later.restart()
        }
        onObjectAdded: later.restart()
        onObjectRemoved: later.restart()
    }
    Timer { id: later; interval: 50; onTriggered: waiting.count() }
}

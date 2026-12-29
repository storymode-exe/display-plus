import QtQuick 2.6
import Nemo.Configuration 1.0
QtObject {
    id: c
    property string key; property var defaultValue
    property var value
    property var held: Store.all[key]
    function pull() { var v = held === undefined ? defaultValue : held; if (value !== v) value = v }
    onHeldChanged: pull()
    onValueChanged: if (ready && value !== (held === undefined ? defaultValue : held)) Store.set(key, value)
    property bool ready
    Component.onCompleted: { pull(); ready = true }
}

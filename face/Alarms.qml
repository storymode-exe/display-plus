import QtQuick 2.6
import Nemo.DBus 2.0
import Sailfish.Policy 1.0

// Whether an alarm is set, asked of the phone's clock service. Timers and
// calendar reminders are in the same list and don't count.
Item {
    id: alarms
    property bool armed
    // The phone's privacy mode has an icon of its own where the bell goes.
    readonly property bool privacy: AccessPolicy.privacyModeActive
    property var triggers: ({})
    property var isAlarm: ({}) // by the clock's own number for each

    function look() {
        for (var c in triggers) if (isAlarm[c]) { armed = true; return }
        armed = false
    }
    function ask(c) {
        clock.typedCall("get_attributes_by_cookie", [{ type: "u", value: Number(c) }], function (a) {
            alarms.isAlarm[c] = !a.type || a.type === "clock"
            alarms.look()
        })
    }
    function take(map) {
        var known = {}
        for (var c in map) if (isAlarm[c] !== undefined) known[c] = isAlarm[c]
        isAlarm = known
        triggers = map
        for (c in map) if (known[c] === undefined) ask(c)
        look()
    }

    DBusInterface {
        id: clock
        bus: DBus.SystemBus
        service: "com.nokia.time"
        path: "/com/nokia/time"
        iface: "com.nokia.time"
        signalsEnabled: true
        function alarm_triggers_changed(map) { alarms.take(map) }
        Component.onCompleted: call("get_alarm_triggers", [], function (map) { alarms.take(map) })
    }
}

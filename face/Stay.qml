import QtQuick 2.6
import Nemo.DBus 2.0
import Nemo.KeepAlive 1.2

// Keeps the closed phone's outer screen lit. The phone's own service for that screen, shimmer,
// holds it lit for whoever sends the pictures, which is the home screen that this runs in. How
// to ask it, and what it needs to go on, is from Lights for the Callback (hozemigel, MIT).
Item {
    id: stay
    property var face            // reads staying, ringing and lit of it
    property bool shut           // the service only lights a closed phone
    readonly property bool want: !!face && face.staying && shut
    readonly property bool lit: !!face && face.lit
    function ask() { shimmer.call("KeepLit", [true]) }
    // It goes dark about ten seconds after this. A call holds the screen by itself: leave that alone.
    function release() { if (!face.ringing) shimmer.call("KeepLit", [false]) }
    onWantChanged: if (want) ask(); else release()
    onLitChanged: if (lit && want) ask()
    Component.onDestruction: if (want) release()
    // Again now and then: the service lets go if a picture is late, or when a call ends.
    Timer { interval: 5000; repeat: true; running: stay.want; onTriggered: stay.ask() }
    // Closed, the phone could fall asleep and the picture stand still.
    KeepAlive { enabled: stay.want }
    // The service turns the screen off when no new picture comes for a while. This dot
    // makes one, and changes by less than can be seen.
    Rectangle {
        id: beat
        property bool odd
        width: 1; height: 1
        color: odd ? "#010101" : "#000000"
        Timer { interval: 250; repeat: true; running: stay.want && stay.lit; onTriggered: beat.odd = !beat.odd }
    }

    DBusInterface {
        id: shimmer
        bus: DBus.SystemBus
        service: "org.sailfishos.shimmer"
        path: "/org/sailfishos/shimmer"
        iface: "org.sailfishos.shimmer"
    }
    DBusInterface {
        bus: DBus.SystemBus
        service: "com.nokia.mce"
        path: "/com/nokia/mce/signal"
        iface: "com.nokia.mce.signal"
        signalsEnabled: true
        function lid_sensor_filtered_state_ind(state) { stay.shut = state !== "open" }
    }
    DBusInterface {
        bus: DBus.SystemBus
        service: "com.nokia.mce"
        path: "/com/nokia/mce/request"
        iface: "com.nokia.mce.request"
        Component.onCompleted: call("get_lid_sensor_filtered_state", [], function (state) { stay.shut = state !== "open" })
    }
}

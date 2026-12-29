import QtQuick 2.6
import org.nemomobile.systemsettings 1.0

// Whether the phone is on a charger.
Item {
    readonly property bool charging: status.chargerStatus === BatteryStatus.Connected
    BatteryStatus { id: status }
}

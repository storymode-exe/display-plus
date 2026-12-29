import QtQuick 2.6
QtObject { enum ChargerStatus { Disconnected, Connected } property int chargePercentage: Charger.level; property int chargerStatus: Charger.on ? BatteryStatus.Connected : BatteryStatus.Disconnected }

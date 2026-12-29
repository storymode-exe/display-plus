import QtQuick 2.6
MouseArea { property bool highlighted; property bool down: pressed; Rectangle { anchors.fill: parent; color: "#40306090"; visible: parent.highlighted } }

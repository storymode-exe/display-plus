import QtQuick 2.6
// Stands in for the phone's own file, which is not ours to include: a picture of it, as redrawn by Callback Front Screen Editor (MIT).
Rectangle { property bool lit; property bool ringing; property string callerNumber; property string callerName
  property string pic: "green"
  width: 128; height: 160; color: "black"; Image { source: parent.pic + ".png"; visible: !parent.ringing }
  Text { visible: parent.ringing; color: "#18c418"; text: parent.callerName + "\n" + parent.callerNumber; anchors.centerIn: parent } }

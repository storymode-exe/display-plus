import QtQuick 2.6
import com.jolla.lipstick 0.1
ListModel { id: m; dynamicRoles: true; property var filters; property var src: Notes.list
  onSrcChanged: { clear(); for (var i = 0; i < src.length; ++i) append({ modelData: src[i] }) } Component.onCompleted: srcChanged() }

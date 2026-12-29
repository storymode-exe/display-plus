import QtQuick 2.6
import Nemo.DBus 2.0
Item { id: d; property int bus; property string service; property string path; property string iface; property bool signalsEnabled
  function due() { var m = {}; for (var c in Clock.all) m[c] = 1800000000; return m }
  function call(n, a, done) { done(due()) }
  function typedCall(n, a, done) { var t = Clock.all[a[0].value]; done(t === "clock" ? {} : { type: t }) }
  Connections { target: Clock; function onAllChanged() { d.alarm_triggers_changed(d.due()) } } }

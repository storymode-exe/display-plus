pragma Singleton
import QtQuick 2.6
QtObject { property var all: ({}); function set(k, v) { var n = {}; for (var x in all) n[x] = all[x]; n[k] = v; all = n } }

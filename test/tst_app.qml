import QtQuick 2.6
import QtTest 1.0
import Nemo.Configuration 1.0
import "../face/looks.js" as Looks
Rectangle {
  id: win; width: 480; height: 640; color: "#181420"
  Loader { id: l; anchors.fill: parent }
  TestCase {
    name: "App"; when: windowShown; property var p
    function get(k) { return Store.all[k.charAt(0) === "/" ? k : Looks.KEYS + k] }
    function ids() { return p.rows.map(function (r) { return r.id }).join() }
    function go(id) { while (p.row > 0) keyClick(Qt.Key_Up); var i = ids().split(",").indexOf(id); verify(i >= 0, id); while (p.row < i) keyClick(Qt.Key_Down) }
    function snap(n) { wait(250); grabImage(win).save("/tmp/op/test/out/" + n + ".png") }
    function init() {
      Store.all = ({}); Store.set(Looks.PHONE_COLOR, "green"); l.source = ""
      l.setSource("out/qml/pages/MainPage.qml", { face: String(Qt.resolvedUrl("../face/Face.qml")).slice(7), stock: String(Qt.resolvedUrl("Stock.qml")) })
      p = l.item; verify(p); p.status = 2; tryVerify(function () { return p.preview && p.preview.stockStatus === Loader.Ready }) }
    function on() { if (!p.inUse) { go("use"); keyClick(Qt.Key_Right) } }
    function test_set() {
      compare(p.dirty, false); compare(ids(), "use,phoneColor"); on(); compare(p.dirty, true); compare(get(Looks.VIEW), undefined)
      go("look"); keyClick(Qt.Key_Right); go("numbers"); keyClick(Qt.Key_Right); compare(get("look"), undefined); compare(p.preview.look, "stripes")
      p.set(); compare(get("look"), "stripes"); compare(get("numbers"), "before"); compare(get(Looks.VIEW), p.face); compare(p.dirty, false); compare(get(Looks.PHONE_COLOR), "green")
      go("look"); keyClick(Qt.Key_Left); compare(p.dirty, true); keyClick(Qt.Key_Right); compare(p.dirty, false) }
    function test_default_face() {
      Store.set(Looks.VIEW, "/usr/share/harbour-originalplus/x/Face.qml"); p.read(); compare(p.inUse, true); compare(p.preview.plain, false); verify(ids().indexOf("events") > 0)
      go("use"); keyClick(Qt.Key_Left); compare(p.preview.plain, true); compare(p.preview.messages, 0); verify(get(Looks.VIEW) !== Looks.STOCK); p.set(); compare(get(Looks.VIEW), Looks.STOCK); snap("app0") }
    function test_phone_color() { go("phoneColor"); keyClick(Qt.Key_Left); compare(get(Looks.PHONE_COLOR), "green"); compare(get("preview"), "yellow"); p.set(); compare(get(Looks.PHONE_COLOR), "yellow") }
    function test_picker() { on(); go("look"); keyClick(Qt.Key_Left); compare(p.draft.look, "mine"); var a = p.draft.mine; verify(/^#[0-9a-f]{6}$/.test(a), a)
      go("hue"); for (var i = 0; i < 12; ++i) keyClick(Qt.Key_Right); verify(p.draft.mine !== a); compare(String(p.preview.ink), p.draft.mine); compare(get("mine"), undefined); p.set(); compare(get("mine"), p.draft.mine); snap("app2")
      go("bright"); for (i = 0; i < 12; ++i) keyClick(Qt.Key_Left); compare(p.bright, 2)
      p.hue = 5; p.strength = 7; p.bright = 8; p.storeMine(); p.hue = 0; p.strength = 0; p.bright = 10; p.readMine(); compare([p.hue, p.strength, p.bright].join(), "5,7,8") }
    function test_icons() { on(); go("look"); keyClick(Qt.Key_Right); go("moving"); keyClick(Qt.Key_Right); tryVerify(function () { return p.preview.shift > 0 })
      go("events"); keyClick(Qt.Key_Right); compare(p.draft.events, "7"); go("messages"); keyClick(Qt.Key_Right); compare(p.preview.messages, 0); compare(p.preview.others, 1); go("blink"); snap("app3") }
    function test_small() { on(); go("small"); keyClick(Qt.Key_Right); compare(p.draft.small, "clear"); compare(p.preview.clear, true); go("use"); keyClick(Qt.Key_Left); compare(p.preview.clear, false) }
    function test_update_notice() { p.checkVersion(); wait(100); compare(p.outdated, false); p.versionFile = Qt.resolvedUrl("newer.js"); p.checkVersion(); tryCompare(p, "outdated", true) }
    function test_every_look() { on(); go("look"); var n = 0; do { keyClick(Qt.Key_Right); ++n; verify(p.label(p.rows[1]) !== "Not set") } while (p.draft.look !== "original" && n < 40); compare(n, Looks.LOOKS.length) }
  }
}

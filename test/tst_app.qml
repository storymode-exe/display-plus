import QtQuick 2.6
import QtTest 1.0
import Nemo.Configuration 1.0
import "../face/looks.js" as Looks
Rectangle {
  id: win; width: 480; height: 640; color: "#181420"
  property var pushed: null
  QtObject { id: pageStack; function push(u, o) { win.pushed = { url: String(u), at: o.at } } function pop() { win.pushed = null } }
  Loader { id: h; anchors.fill: parent; z: 2 }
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
      Store.set(Looks.VIEW, "/usr/share/harbour-displayplus/x/Face.qml"); p.read(); compare(p.inUse, true); compare(p.preview.plain, false); verify(ids().indexOf("events") > 0)
      go("use"); keyClick(Qt.Key_Left); compare(p.preview.plain, true); compare(p.preview.messages, 0); verify(get(Looks.VIEW) !== Looks.STOCK); p.set(); compare(get(Looks.VIEW), Looks.STOCK); snap("app0") }
    function test_phone_color() { go("phoneColor"); keyClick(Qt.Key_Left); compare(get(Looks.PHONE_COLOR), "green"); compare(get("preview"), "yellow"); p.set(); compare(get(Looks.PHONE_COLOR), "yellow") }
    function test_picker() { on(); go("look"); keyClick(Qt.Key_Left); compare(p.draft.look, "mine"); var a = p.draft.mine; verify(/^#[0-9a-f]{6}$/.test(a), a)
      go("mine0"); for (var i = 0; i < 12; ++i) keyClick(Qt.Key_Right); verify(p.draft.mine !== a); compare(String(p.preview.ink), p.draft.mine); compare(get("mine"), undefined); p.set(); compare(get("mine"), p.draft.mine); snap("app2")
      go("mine1"); for (i = 0; i < 12; ++i) keyClick(Qt.Key_Left); compare(p.mix.mine[1], 0); keyClick(Qt.Key_Right); compare(p.mix.mine[1], 1); compare(p.savedColors.length, 0); verify(ids().indexOf("mineSaved,") < 0)
      p.mix = { mine: [10, 7], lineMine: [0, 10] }; p.storeMine("mine"); p.mix = { mine: [0, 0], lineMine: [0, 10] }; p.readMine("mine"); compare(p.mix.mine.join(), "10,7") }
    function arrows(o, y, out) { for (var i = 0; i < o.children.length; ++i) { var c = o.children[i]; if (/^arrow/.test(c.objectName)) { var at = c.mapToItem(win, 0, 0); if (Math.abs(at.y - y) < 2) out.push(c) } else arrows(c, y, out) } return out }
    function test_touch() { on(); p.row = 0; wait(50); var a = arrows(p, 256 + p.rowHeight, []); compare(a.length, 2); verify(a[0].width >= 100 && a[0].height >= 80)
      mouseClick(a[1]); compare(p.draft.look, "stripes"); compare(p.row, 1); mouseClick(a[1]); compare(p.draft.look, "down"); mouseClick(a[0]); compare(p.draft.look, "stripes")
      go("look"); keyClick(Qt.Key_Left); keyClick(Qt.Key_Left); compare(p.draft.look, "mine"); p.row = 0; wait(50); a = arrows(p, 256 + 2 * p.rowHeight, []); compare(p.rows[2].id, "mine0")
      mousePress(a[1]); wait(1600); mouseRelease(a[1]); var h = p.mix.mine[0]; verify(h >= 18, h); wait(300); compare(p.mix.mine[0], h); mouseClick(a[0]); compare(p.mix.mine[0], h - 1) }
    function test_lines() { on(); go("lineLook"); keyClick(Qt.Key_Left); compare(p.draft.lineLook, "mine"); go("lineMine0"); keyClick(Qt.Key_Right); compare(String(p.preview.lineInk), p.draft.lineMine); go("effect"); keyClick(Qt.Key_Right); compare(p.draft.effect, "wake"); go("gap"); keyClick(Qt.Key_Right); compare(p.preview.gap, true) }
    function test_old_gaps() { Store.set(Looks.KEYS + "look", "gaps"); Store.set(Looks.VIEW, "/usr/share/harbour-displayplus/x/Face.qml"); p.read(); compare(p.draft.look, "stripes"); compare(p.draft.gap, "on"); compare(p.dirty, true); Store.set(Looks.KEYS + "look", "wide"); p.read(); compare(p.draft.look, "down") }
    // Back and forth, by touch and with every option on: nothing breaks, and the row tapped lives on.
    function test_back_and_forth() { on(); go("effect"); keyClick(Qt.Key_Right); go("small"); keyClick(Qt.Key_Right)
      for (var i = 0; i < 8; ++i) { p.row = 0; wait(20); var a = arrows(p, 256, []); mouseClick(a[0]); compare(p.inUse, false); mouseClick(a[1]); compare(p.inUse, true); a = arrows(p, 256 + p.rowHeight, []); var n = p.rows.length; mouseClick(a[1]); mouseClick(a[0]); compare(p.draft.look, "original") } verify(p.rows.length <= 31) }
    function test_saved() { on(); go("look"); keyClick(Qt.Key_Left); var a = p.draft.mine; go("mineSave"); compare(p.label(p.rows[p.row]), "Save this color"); keyClick(Qt.Key_Return); compare(get("saved"), a); compare(p.label(p.rows[p.rows.length && ids().split(",").indexOf("mineSave")]), "Remove from saved")
      go("mine0"); for (var i = 0; i < 9; ++i) keyClick(Qt.Key_Right); var b = p.draft.mine; go("mineSave"); keyClick(Qt.Key_Return); compare(get("saved"), a + " " + b)
      go("mineSaved"); keyClick(Qt.Key_Left); compare(p.draft.mine, a); compare(p.label(p.rows[p.row]), "1 of 2"); snap("app5"); go("lineLook"); keyClick(Qt.Key_Right); go("lineMineSaved"); keyClick(Qt.Key_Right); compare(p.draft.lineMine, a)
      go("mineSave"); keyClick(Qt.Key_Return); compare(get("saved"), b); compare(get("mine"), undefined); verify(p.rows.length <= 31) }
    function test_old_color() { Store.set(Looks.KEYS + "look", "#b050ff"); p.read(); compare(p.draft.look, "mine"); compare(p.draft.mine, "#b050ff"); compare(p.dirty, true) }
    // Every option has its place on the help page, which opens there.
    function test_help() { on(); keyClick(Qt.Key_Asterisk); compare(win.pushed.at, "use"); win.pushed = null; mouseClick(p, 480 - 40, 40); compare(win.pushed.at, "use"); snap("app6")
      go("look"); keyClick(Qt.Key_Left); go("mineSave"); keyClick(Qt.Key_Return); go("lineLook"); keyClick(Qt.Key_Left)
      l.visible = false; h.setSource(win.pushed.url, { at: "" }); verify(h.item); var all = ids().split(",").concat("phoneColor", "moving"); verify(all.length > 20)
      for (var i = 0; i < all.length; ++i) { h.item.at = all[i]; verify(h.item.picked > 0, all[i]) }
      h.setSource(""); h.setSource(win.pushed.url, { at: "" }); h.item.status = 2; snap("help0"); keyClick(Qt.Key_Down); compare(h.item.moved, true); h.setSource(""); h.setSource(win.pushed.url, { at: "small" }); h.item.status = 2; snap("help1"); keyClick(Qt.Key_Asterisk); compare(win.pushed, null)
      h.setSource(win.pushed ? "" : ""); l.visible = true }
    function test_numbers() { var c = [["555-010-0199", "555|010-0199"], ["+15550100199", "+1555|0100199"], ["+1 555 010 0199", "+1 555|010 0199"], ["555-0100", "555-0100|"], ["", "HIDDEN|NUMBER"]]
      for (var i = 0; i < c.length; ++i) compare(Looks.caller("", c[i][0]).join("|"), c[i][1]); compare(Looks.caller("Ann", "5").join("|"), "Ann|5"); compare(Looks.clock(3725), "1:02:05"); compare(Looks.clock(65), "1:05"); compare(Looks.passing("ABCDEFGHIJ", 4, 0), "ABCD") }
    function test_scenes() { on(); go("call"); compare(p.preview.ringing, true); snap("app7"); keyClick(Qt.Key_Right); compare(p.draft.call, "off"); go("music"); compare(p.preview.ringing, false); compare(p.preview.sample.track.title, "Blue Danube"); keyClick(Qt.Key_Left); compare(p.draft.music, "on"); go("musicShow"); snap("app8"); keyClick(Qt.Key_Right); compare(p.draft.musicShow, "played"); compare(get("music"), undefined); go("musicStay"); keyClick(Qt.Key_Right); compare(p.draft.musicStay, "on"); compare(p.preview.staying, false); snap("app10"); go("blink"); compare(p.preview.sample.track, null) }
    function test_charge() { on(); go("charge"); compare(p.preview.charge, "bolt"); snap("app9"); keyClick(Qt.Key_Right); compare(p.draft.charge, "bars"); compare(p.preview.charge, "bars"); keyClick(Qt.Key_Right); compare(p.preview.charge, "off"); keyClick(Qt.Key_Left); go("blink"); compare(p.preview.charge, "off"); p.set(); compare(get("charge"), "bars") }
    function test_icons() { on(); go("look"); keyClick(Qt.Key_Right); go("moving"); keyClick(Qt.Key_Right); tryVerify(function () { return p.preview.shift > 0 })
      go("events"); keyClick(Qt.Key_Right); compare(p.draft.events, "7"); go("messages"); keyClick(Qt.Key_Right); compare(p.preview.messages, 0); compare(p.preview.others, 1); go("blink"); snap("app3") }
    function test_small() { on(); go("small"); keyClick(Qt.Key_Right); compare(p.draft.small, "clear"); compare(p.preview.clear, "clear"); go("use"); keyClick(Qt.Key_Left); compare(p.preview.clear, "original") }
    function test_update_notice() { p.checkVersion(); wait(100); compare(p.outdated, false); p.versionFile = Qt.resolvedUrl("newer.js"); p.checkVersion(); tryCompare(p, "outdated", true) }
    function test_every_look() { on(); go("look"); var n = 0; do { keyClick(Qt.Key_Right); ++n; verify(p.label(p.rows[1]) !== "Not set") } while (p.draft.look !== "original" && n < 40); compare(n, Looks.LOOKS.length) }
  }
}

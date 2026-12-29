import QtQuick 2.6
import QtTest 1.0
import Nemo.Configuration 1.0
import com.jolla.lipstick 0.1
import org.nemomobile.systemsettings 1.0
import Nemo.DBus 2.0
import org.nemomobile.calendar.lightweight 1.0
import Sailfish.Policy 1.0
import "../face"
import "../face/looks.js" as Looks
Rectangle {
  id: win; width: 128; height: 160; color: "black"
  property string file: "Stock.qml"
  Component { id: made; Face { stock: Qt.resolvedUrl(win.file); lit: true } }
  Component { id: entry; QtObject { property string category; property int itemCount; property bool isTransient; property bool userRemovable; property var timestamp: 1; property string appIcon; property var hints: ({}) } }
  TestCase {
    name: "Face"; when: windowShown; property var f
    function set(k, v) { Store.set(k.charAt(0) === "/" ? k : Looks.KEYS + k, v) }
    function note(c, n, t, stuck) { return entry.createObject(win, { category: c, itemCount: n || 1, isTransient: !!t, userRemovable: !stuck }) }
    function init() { Charger.on = false; Charger.level = 85; Store.all = ({}); Notes.list = []; Clock.all = ({}); Diary.total = 0; Diary.updates = 0; AccessPolicy.privacyModeActive = false; f = made.createObject(win); tryCompare(f, "stockStatus", Loader.Ready); wait(150) }
    function cleanup() { f.destroy(); wait(20) }
    function px(x, y) { var i = grabImage(f); return [Math.round(i.red(x, y)), Math.round(i.green(x, y)), Math.round(i.blue(x, y))] }
    function snap(n) { wait(200); grabImage(f).save("/tmp/op/test/out/" + n + ".png") }
    // a point inside the brightest part of the clock: the top battery block edge
    function test_original_untouched() {
      var a = grabImage(f); compare(f.original, true)
      var p = px(116, 17); verify(p[1] > 150 && p[0] < 60, p); snap("original") }
    function test_color() { set("look", "#ff28e0"); set(Looks.PHONE_COLOR, "green"); wait(200); var p = px(116, 17); verify(p[0] > 240 && p[1] < 50 && p[2] > 90 && p[2] < 170, p); f.sample = {}; wait(150); p = px(116, 17); verify(p[0] > 240 && p[1] > 30 && p[2] > 210, p) }
    function test_mine_live() { set("look", "mine"); set("mine", "#3060ff"); wait(200); var p = px(116, 17); verify(p[2] > 180 && p[0] < 100, p); set("mine", "bad"); wait(100); compare(String(f.ink), "#00ffc6"); set("mine", "#800040"); compare(String(f.ink), "#ff0080") }
    function test_bad_look() { set("look", "nonsense"); compare(f.original, true) }
    function test_counts() {
      Notes.list = [note("x-nemo.messaging.sms", 3), note("x-nemo.messaging.im"), note("x-nemo.email", 2), note("x-nemo.messaging.sms.preview"), note("x", 1, true), note("usb", 1, false, true)]
      wait(200); compare(f.messages, 4); compare(f.others, 2)
      set("messages", "off"); compare(f.messages, 0); compare(f.others, 2)
      Notes.list = []; wait(200); compare(f.others, 0) }
    function test_missed_calls() { function call(n) { return entry.createObject(win, { itemCount: n, userRemovable: true, appIcon: "image://theme/icon-lock-missed-call", hints: { "x-nemo-feedback": "call_exists" } }) }
      Notes.list = [call(1), call(2), note("x-nemo.email")]; wait(200); compare(f.calls, 3); compare(f.others, 1); compare(f.messages, 0); set("calls", "off"); compare(f.calls, 0); compare(f.others, 1); set("calls", "on")
      f.sample = { messages: 120, calls: 120, others: 120, event: true, alarm: true }; snap("missed_full"); f.sample = { messages: 3, calls: 2, others: 1, event: true, alarm: true }; snap("missed") }
    function test_call_passes_through() { f.callerName = "Ada"; f.ringing = true; Notes.list = [note("x")]; wait(200); var i = grabImage(f); compare(i.red(60, 133) + i.green(60, 133), 0); snap("call") }
    // As the phone's message service sends them since categories went away.
    function test_plain_sms() {
      var sms = entry.createObject(win, { itemCount: 1, userRemovable: true, appIcon: "icon-lock-sms", hints: { "x-nemo-feedback": "sms,sms_exists" } })
      var chat = entry.createObject(win, { itemCount: 2, userRemovable: true, hints: { "x-nemo-feedback": "chat_exists" } })
      var voice = entry.createObject(win, { itemCount: 1, userRemovable: true, appIcon: "icon-lock-voicemail", hints: { "x-nemo-feedback": "sms,sms_exists" } })
      var call = entry.createObject(win, { itemCount: 1, userRemovable: true, appIcon: "icon-lock-missed-call", hints: { "x-nemo-feedback": "call_exists" } })
      Notes.list = [sms, chat, voice, call]; wait(200); compare(f.messages, 3); compare(f.others, 1); compare(f.calls, 1) }
    function test_alarm() {
      compare(f.alarm, false); Clock.all = { 5: "countdown", 6: "event" }; compare(f.alarm, false)
      Clock.all = { 5: "countdown", 7: "clock" }; compare(f.alarm, true); snap("alarm")
      AccessPolicy.privacyModeActive = true; compare(f.privacy, true); snap("privacy")
      set("alarm", "off"); compare(f.alarm, false); set("alarm", "on"); compare(f.alarm, true)
      Clock.all = {}; compare(f.alarm, false) }
    function test_events() {
      compare(f.event, false); Diary.total = 2; compare(f.event, true); compare(Diary.span, 0); snap("event")
      set("events", "7"); compare(Diary.span, 6)
      var u = Diary.updates; f.lit = false; f.lit = true; compare(Diary.updates, u + 1)
      set("events", "off"); compare(f.event, false) }
    function test_charging() { compare(f.charge, "off"); var a = grabImage(f); Charger.on = true; compare(f.charge, "bolt"); set("charge", "off"); compare(f.charge, "off"); wait(100); verify(a.equals(grabImage(f))); set("charge", "bars"); compare(f.charge, "bars"); f.plain = true; compare(f.charge, "off"); f.plain = false; Charger.on = false; compare(f.charge, "off") }
    function test_plain() { f.sample = { messages: 3, others: 1, alarm: true, event: true }; set("look", "#ff28e0"); f.plain = true; compare(f.original, true); compare(f.messages, 0); compare(f.alarm, false); compare(f.event, false); snap("plain") }
    function test_blink() { set("blink", "on"); Notes.list = [note("x")]; wait(150); verify(f.blinks > 0); tryCompare(f, "blinks", 0, 7000) }
    function test_moving() { set("look", "down"); wait(250); compare(f.shift, 0); set("moving", "on"); wait(350); verify(f.shift > 0 && f.shift < 0.5); set("moving", "off"); wait(50); set("moving", "reverse"); wait(250); verify(f.shift > 0.5); f.lit = false; wait(150); compare(f.shift, 0) }
    function test_effects() {
      set("effect", "wake"); wait(50); compare(f.glowing, f.linesApart); if (!f.circuit) return
      f.since = 4300; tryCompare(f, "glowing", false, 1000); f.lit = false; wait(100); f.lit = true; compare(f.glowing, false) // a flicker of lit
      f.lit = false; wait(1600); f.lit = true; verify(f.since < 100); compare(f.glowing, true)
      set("effect", "pulse"); wait(600); compare(f.glowing, true); verify(f.since > 200); snap("fx_pulse"); f.lit = false; wait(100); compare(f.glowing, false)
      set("effect", "off"); compare(f.linesApart, false); set("lineLook", "#20d020"); f.sample = { messages: 1 }; set("look", "#b050ff"); wait(200); var p = px(60, 31); verify(p[1] > 60 && p[0] < 50, p); p = px(116, 17); verify(p[0] > 150, p); snap("fx_line"); f.plain = true; compare(f.linesApart, false) }
    function test_small_back() { set(Looks.PHONE_COLOR, "green"); wait(200); if (!f.letters.length) return; var a = grabImage(f); set("small", "clear"); wait(150); verify(!grabImage(f).equals(a)); set("small", "original"); wait(150); verify(grabImage(f).equals(a)) }
    function test_sent_colors() { // what looked right on the phone: hue 270 as (.68, 0, 1)
      function sent(h) { set("look", "mine"); set("mine", h); wait(150); return px(116, 17).map(function (v) { return v * 255 / full }) }
      var full = 255; full = sent("#ff0000")[0]
      var p = sent("#8000ff"); verify(Math.abs(p[0] / p[2] - 0.69) < 0.03 && p[1] < 5, p)
      function near(h, c) { p = sent(h); var top = Math.max(p[0], p[1], p[2]); p = p.map(function (v) { return v * 255 / top }); for (var i = 0; i < 3; ++i) verify(Math.abs(p[i] - c[i]) < 5, h + " " + p) }
      near("#ff8000", [255, 64, 0]); near("#ff00ff", [255, 0, 160]); // picked in the color test
      near("#ffa500", [255, 104, 0]); near("#ffde00", [255, 192, 0]); near("#00b7ff", [0, 183, 255]); near("#00ff00", [0, 255, 0]); near("#ffffff", [255, 216, 160]) } // the phone's own
    function test_chart() { var k = ["hues", "warm", "cool", "strength"]; set("look", "mine"); set("mine", "#ff00ff")
      for (var i = 0; i < 4; ++i) { set("test", k[i]); snap("chart_" + k[i]) } set("test", "on"); wait(100); compare(f.test, "hues"); compare(px(4, 5).join(), "255,0,0"); compare(px(68, 5).join(), "255,64,0")
      f.ringing = true; wait(100); verify(px(68, 5).join() !== "255,64,0"); f.ringing = false; set("test", "off"); wait(100); verify(px(68, 5).join() !== "255,64,0") }
    function test_missing_stock() { f.stock = Qt.resolvedUrl("Nope.qml"); wait(300); compare(f.stockStatus, Loader.Error); snap("spare") }
    function test_snaps() {
      f.sample = { messages: 3, others: 1, alarm: true, event: true }
      var a = ["original", "stripes", "down", "across", "#ffb000", "#ff4fa0", "#b050ff", "#5a50ff", "#00f0ff", "#a0ff20", "#ffffff"]
      for (var i = 0; i < a.length; ++i) { set("look", a[i]); set(Looks.PHONE_COLOR, "green"); snap("look" + i) }
      set("numbers", "before"); f.sample = { messages: 128, others: 112, alarm: true, event: true }; snap("before") }
  }
}

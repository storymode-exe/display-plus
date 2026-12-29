import QtQuick 2.6
import "looks.js" as Looks

// What is playing, in place of the date and the clock: 58 dots high.
Item {
    id: music
    property var track       // title, artist, album, length, elapsed, going
    property string under    // artist, album or both
    property string show     // left, played or bars
    property bool lit
    property int tick
    property Component glyph
    property string family
    readonly property string second: !track ? "" : Looks.under(track, under)
    readonly property bool timed: !!track && track.length > 0
    readonly property bool scrolls: title.over || other.over
    width: 128; height: 58
    Line { id: title; y: 2; text: music.track ? music.track.title : ""; tick: music.tick; glyph: music.glyph; family: music.family }
    Line { id: other; y: 19; small: true; text: music.second; tick: music.tick; glyph: music.glyph; family: music.family }

    Line {
        visible: music.show !== "bars"
        y: 36; small: true; glyph: music.glyph; family: music.family
        text: !music.track ? "" : music.show === "left" && music.timed ? "-" + Looks.clock(music.track.length - music.track.elapsed)
            : Looks.clock(music.track.elapsed) + (music.timed ? " / " + Looks.clock(music.track.length) : "")
    }
    Rectangle { visible: music.show !== "bars" && music.timed; x: 14; y: 53; width: 100; height: 3; color: "#505050" }
    Rectangle { visible: music.show !== "bars" && music.timed; x: 14; y: 53; height: 3; color: "white"
        width: visible ? Math.round(100 * Math.max(0, Math.min(1, music.track.elapsed / music.track.length))) : 0 }

    // Bars that move while something plays. The outer screen can't hear the sound, so they don't follow it.
    property int beat
    Timer { interval: 160; repeat: true; running: music.lit && music.show === "bars" && !!music.track && music.track.going; onTriggered: ++music.beat }
    Repeater {
        model: music.show === "bars" ? 14 : 0
        Item {
            x: 9 + index * 8; y: 36; width: 6; height: 20
            readonly property int high: music.track && music.track.going ? Looks.bar(index, music.beat) : 1
            Repeater { model: 5; Rectangle { y: 16 - index * 4; width: 6; height: 3; color: "white"; visible: index < parent.high } }
        }
    }
}

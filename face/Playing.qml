import QtQuick 2.6
import Amber.Mpris 1.0
import "looks.js" as Looks

// What is playing, from any app that tells the home screen. Stays for a minute
// after a pause. How to read it is from Callback Front Screen (MIT).
Item {
    id: playing
    property bool lit
    readonly property var meta: controller.metaData
    readonly property bool going: controller.playbackStatus === Mpris.Playing
    readonly property bool active: (going || hold.running) && title !== ""
    readonly property string title: Looks.words(meta ? meta.title : "")
    readonly property string artist: Looks.words(meta ? meta.contributingArtist || meta.albumArtist : "")
    readonly property string album: Looks.words(meta ? meta.albumTitle : "")
    readonly property int length: Looks.seconds(meta ? meta.duration : 0, String(controller.currentService))
    property int elapsed
    function look() { elapsed = Math.round((Number(controller.position) || 0) / 1000) }
    onGoingChanged: { look(); if (going) hold.stop(); else hold.restart() }
    onTitleChanged: look()
    onLitChanged: if (lit) look()
    MprisController { id: controller }
    Timer { id: hold; interval: 60000 }
    Timer { interval: 1000; repeat: true; running: playing.lit && playing.going; onTriggered: playing.look() }
}

// What every option does. Opens at the one that was picked. Up and down scroll.
import QtQuick 2.6
import Sailfish.Silica 1.0

Page {
    id: help
    property string at // the id of the row that was picked, as in MainPage
    property bool moved // the person has scrolled
    readonly property var topics: [
        { of: [], name: "Getting around", text: "Up and down pick an option. Left and right change it, and so do the big arrows. Hold an arrow to move faster.\n\nThe picture at the top shows your changes. The outer screen stays as it was until you press Set, the right key. Leave without Set and your changes are dropped.\n\nPress * for this page. It opens at the option you are on." },
        { of: ["use"], name: "Outer screen", text: "Default face is Commodore's own screen with nothing added. Display+ is the same screen with the options below. You can switch back at any time." },
        { of: ["look", "phoneColor"], name: "Color", text: "Original keeps Commodore's colors. Phone's color, below it, is the same choice as in the phone's settings.\n\nAll-over stripes puts the five rainbow stripes on everything, not only the numbers. Rainbow Horizontal and Rainbow Vertical blend from one color to the next.\n\nMy color lets you mix your own." },
        { of: ["mine0", "mine1", "mineSaved", "mineSave"], name: "My color", text: "Hue goes around the color wheel. Strength goes from white at 0% to full color at 100%.\n\nCommodore's own colors are near these hues:\nRed 0, orange 38, yellow 53, green 120, blue 197.\n\nSave this color keeps it in your list, right away. Saved color goes through the list. To take one out, go to it and pick Remove from saved." },
        { of: ["gap"], name: "Gaps in the numbers", text: "Cuts thin dark lines through the clock, the date and AM/PM, as in Commodore's Rainbow. Clearer text leaves them out of the small letters." },
        { of: ["moving"], name: "Moving colors", text: "Rainbow colors drift slowly while the outer screen is lit. Reverse goes the other way. Only for the stripes and the rainbows." },
        { of: ["lineLook", "lineMine0", "lineMine1", "lineMineSaved", "lineMineSave"], name: "Line color", text: "The circuit lines in the background can have a color of their own. Pick My color here, then set its hue and strength. Saved colors are shared with My color above." },
        { of: ["effect"], name: "Line effect", text: "Pulse when lit sends two waves of light through the lines when the outer screen comes on. Keep pulsing repeats them. Breathing slowly dims and brightens the lines.\n\nThe lines are a little darker between waves." },
        { of: ["messages"], name: "Message icon", text: "An envelope with the number of new texts and chat messages. While a conversation is open on the phone, its messages are not counted." },
        { of: ["calls"], name: "Missed call icon", text: "A phone with an arrow and the number of missed calls. It goes away once you have seen or cleared them on the phone." },
        { of: ["others"], name: "Other apps icon", text: "Four small squares with the number of other notifications waiting." },
        { of: ["events"], name: "Calendar icon", text: "Shows when there is something in your calendar today, or in the next 7 or 30 days." },
        { of: ["alarm"], name: "Alarm bell", text: "A bell at the top when an alarm is set on the phone's clock." },
        { of: ["charge"], name: "While charging", text: "Shows on the battery at the top that the phone is charging: a lightning bolt in the middle, or bars that keep filling up. The bars start from the real charge and stay still at 100%.\n\nOriginal shows only the charge, as Commodore does.\n\nThe picture at the top shows an example while you are on this option." },
        { of: ["numbers"], name: "Icon numbers", text: "Puts the count after the icon, before it, or leaves it out." },
        { of: ["small"], name: "Clearer text", text: "The original shows the unlit parts of each letter faintly, which can blur small text.\n\nSmall text makes the battery, the date and AM/PM solid. Everything also removes the faint parts behind the clock." },
        { of: ["blink"], name: "Blink new icons", text: "The message, missed call and other apps icons blink for about five seconds when something new arrives." },
        { of: ["call"], name: "Call screen", text: "Name and number shows who is calling with the number under it, or the number alone, large, if it isn't in your contacts. Original is Commodore's, with the number on top.\n\nThe picture at the top shows an example while you are on this option." },
        { of: ["music", "musicUnder", "musicShow", "musicStay"], name: "Music screen", text: "While music or other audio plays, its title takes the place of the date and the clock, and the time moves below it. A minute after you pause, the clock comes back.\n\nUnder the title you can have the artist, the album or both. Below that comes the time left, the time played or moving bars. The bars are only for show and don't follow the sound.\n\nStay lit during music keeps the outer screen on for as long as something plays. It goes dark as usual after you pause. This uses more battery.\n\nPeople near you can read what you are playing." },
        { of: ["test"], name: "Color test", text: "Fills the outer screen with colors, each with its number, to help you choose a hue or strength for My color. Press Set to see it there.\n\nIt covers the clock, so turn it Off and press Set when you are done." }
    ]
    readonly property int picked: { for (var i = 0; i < topics.length; ++i) if (topics[i].of.indexOf(at) >= 0) return i; return 0 }

    function scroll(by) { moved = true; flick.contentY = Math.max(0, Math.min(flick.contentHeight - flick.height, flick.contentY + by)) }
    function place() {
        var t = parts.itemAt(picked)
        if (!moved && t) flick.contentY = picked < 2 ? 0 : Math.max(0, Math.min(flick.contentHeight - flick.height, t.y - 12))
    }
    onStatusChanged: if (status === PageStatus.Active) { keys.forceActiveFocus(); place() }

    Item {
        id: keys
        focus: true
        Keys.onPressed: {
            if (event.key === Qt.Key_Up) help.scroll(-160)
            else if (event.key === Qt.Key_Down) help.scroll(160)
            else if (event.key === Qt.Key_Asterisk) pageStack.pop()
            else return
            event.accepted = true
        }
    }
    SilicaFlickable {
        id: flick
        anchors.fill: parent
        contentHeight: list.height
        onContentHeightChanged: help.place()
        onMovementStarted: help.moved = true
        VerticalScrollDecorator {}
        Column {
            id: list
            width: parent.width
            topPadding: 20; bottomPadding: 40
            spacing: 28
            Repeater {
                id: parts
                model: help.topics.length
                Column {
                    readonly property var topic: help.topics[index]
                    x: Theme.horizontalPageMargin; width: list.width - 2 * x
                    spacing: 6
                    Label { width: parent.width; wrapMode: Text.Wrap; font.pixelSize: Theme.fontSizeSmall * 1.15; color: Theme.highlightColor; text: topic.name }
                    Label { width: parent.width; wrapMode: Text.Wrap; font.pixelSize: Theme.fontSizeSmall; color: Theme.primaryColor; text: topic.text }
                }
            }
        }
    }
}

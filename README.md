# Display+

Keeps the Commodore Callback 8020's own outer screen and adds to it: a color of your own, three
rainbows, and pixel icons: waiting messages, missed calls and other notifications with a count, a calendar event, an alarm that is set, and a battery that shows when it is charging. It can show who is calling and what is playing in the same style. Changes no system files.

It shows the phone's own `AuxDisplay.qml` and recolors it as it is drawn, so that file is not copied or included here.
It changes one user setting, `/desktop/lipstick-jolla-home/aux_display_view`, only when you switch it on. The
**Phone's color** row changes the same setting as Settings > Display > Outer display color. Its own choices are
under `/apps/harbour-displayplus/`. Removing the package brings the original back. By hand:

    dconf reset /desktop/lipstick-jolla-home/aux_display_view

This relies on how Sailfish OS 5.3 works today; an update could change it. Unofficial, not made or endorsed by Commodore or Jolla.

Build: `./build.sh`. Test: `test/run.sh tst_face.qml tst_app.qml`, which logs to /tmp.

Thanks: Callback Front Screen (robinmaypanpan, MIT), for how to read notifications and music and package a screen like this,
and Callback Front Screen Editor (darkuni, MIT), whose redrawing of the original is the test picture. MIT license.

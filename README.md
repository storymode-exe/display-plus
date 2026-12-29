# Display+

<img src="docs/icon.png" width="96" alt="The Display+ icon: a closed phone with rainbow stripes and a plus">

Display+ keeps the Commodore Callback 8020's own outer screen and adds to it. Everything it adds can be turned off.

![Four outer screens: the clock with icons, rainbow stripes while charging, an incoming call, and music](docs/screens.png)

- **Colors:** All-over stripes, Rainbow Horizontal, Rainbow Vertical, or a color you mix and save yourself. The circuit lines can have their own color, and light that pulses through them.
- **Icons:** new messages, missed calls and other notifications with a count, calendar events, and an alarm bell.
- **Battery:** a lightning bolt or moving bars while the phone charges.
- **Calls:** the caller's name with the number under it.
- **Music:** title, artist or album, and the time, in place of the clock (off until you turn it on). The outer screen can stay lit while it plays.
- **Clearer text:** Commodore's lettering without the faint parts behind it.

## Install

1. Download the `.rpm` file from this repository's Releases page and copy it to the phone.
2. On the phone, allow **Settings > Untrusted software**.
3. Open the file on the phone and install it. **Easier from a computer:** [Callback Command Center](https://github.com/darkuni/Callback-Command-Center) by darkuni can install the `.rpm` for you by drag and drop. Its Screen tab and Display+ both change the outer screen, so whichever you set last is the one you see.
4. Open **Display+**, set **Outer screen** to **Display+**, and press **Set** (the right key).

Nothing changes on the outer screen until you press Set. Press `*` in the app for help with each option.

<img src="docs/app.png" width="240" alt="The Display+ app, with a preview of the outer screen above the options">

## Going back

Set **Outer screen** to **Default face**, or remove the app: both bring the original back. By hand:

    dconf reset /desktop/lipstick-jolla-home/aux_display_view

## How it works

Display+ changes no system files. It loads the phone's own `AuxDisplay.qml` from the phone and recolors it as it is drawn, so that file is not copied or included here. It switches on through one user setting, `/desktop/lipstick-jolla-home/aux_display_view`. The **Phone's color** option changes the same setting as Settings > Display > Outer display color. Its own choices are kept under `/apps/harbour-displayplus/`.

This relies on how Sailfish OS 5.3 works today, and an update could change it.

## Build and test

`./build.sh` makes the `.rpm` in `dist/`. It needs `rpmbuild`, and Python with Pillow.

`test/run.sh tst_face.qml tst_app.qml` runs the tests and logs to `/tmp`. It needs `qmltestrunner` and `xvfb-run`.

## Thanks

- Callback Front Screen (robinmaypanpan, MIT), for how to read notifications and music, and how to package a screen like this.
- Lights for the Callback (hozemigel, MIT), for how to keep the outer screen lit.
- Callback Front Screen Editor (darkuni, MIT), whose redrawing of the original screen is the test picture.

## License

MIT. Display+ is unofficial, and is not made or endorsed by Commodore or Jolla.

## AI disclosure

Display+ was made with AI. Claude, by Anthropic, wrote the code, the tests and this page, and drew the icons. storymode-exe came up with the app, directed the design, and tested it on a real Callback 8020.

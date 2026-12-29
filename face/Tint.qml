import QtQuick 2.6
import "looks.js" as Looks

// Recolors what it is given and keeps its light and dark, so the dim circuit
// lines stay dim. Used as a layer effect over the whole 128x160 screen.
ShaderEffect {
    property string look        // "" keeps the colors as they are
    property color mine: "white"
    property real peak: 1
    property real shift
    // One run of the small stripes: how tall, and where one starts. As drawn, the clock's.
    property real tall: 30
    property real start: 77

    // The outer screen shows colors differently from the inside one: dark red and
    // green come out much lighter, and blue is nearly full from very little and
    // stronger than both. This makes up for it, for a color of the person's own.
    // The rainbows are sent as the phone sends its own.
    property bool outer
    property real undo: outer && kind === 0 ? 1 : 0

    readonly property bool plain: !Looks.moves(look)
    property color c0: plain ? mine : Looks.STRIPES[0]
    property color c1: Looks.STRIPES[1]
    property color c2: Looks.STRIPES[2]
    property color c3: Looks.STRIPES[3]
    property color c4: Looks.STRIPES[4]
    // 0 one color, 1 stripes, 2 smooth, 3 as it is
    property real kind: look === "" ? 3 : plain ? 0 : look === "stripes" ? 1 : 2
    // Where in the rainbow a point is.
    property vector3d place: look === "stripes" ? Qt.vector3d(0, 160 / tall, -start / tall)
                           : look === "across" ? Qt.vector3d(1, 0, 0) : Qt.vector3d(0, 1, 0)

    // With gaps, the date, the clock and AM/PM are each cut into five as the phone's own
    // rainbow cuts them, with a dark row between. Lines, icons and the top bar stay whole:
    // a gap would swallow them. Each is x from, x to, y from, height; a call has other rows.
    property bool ringing
    property bool board // the lines are in the picture
    property real lines: board && !ringing ? 1 : 0
    property bool cut
    property bool whole // the five colors of each row, but no dark lines between
    property real solid: whole ? 1 : 0
    readonly property vector4d none: Qt.vector4d(0, 0, 0, 0)
    property vector4d row0: !cut && !whole ? none : ringing ? Qt.vector4d(0, 128, 53, 30) : Qt.vector4d(25, 105, 53, 15)
    property vector4d row1: !cut && !whole ? none : ringing ? Qt.vector4d(0, 128, 92, 15) : Qt.vector4d(9, 119, 77, 30)
    property vector4d row2: !cut && !whole || ringing ? none : Qt.vector4d(55, 73, 114, 12)

    // A ring of light going out from the clock: how far it is, in dots; how bright it is
    // left before the ring, behind it, and in it.
    property real ring: 1000
    property vector3d light: Qt.vector3d(1, 1, 0)

    // The way back from what the screen shows is from Callback Front Screen (MIT).
    fragmentShader: "
        #ifdef GL_ES
        precision highp float;
        #endif
        varying vec2 qt_TexCoord0;
        uniform sampler2D source;
        uniform float qt_Opacity;
        uniform vec4 c0; uniform vec4 c1; uniform vec4 c2; uniform vec4 c3; uniform vec4 c4;
        uniform float kind; uniform float peak; uniform float shift; uniform float undo; uniform float solid; uniform float ring; uniform float lines;
        uniform vec3 place; uniform vec3 light;
        uniform vec4 row0; uniform vec4 row1; uniform vec4 row2;
        vec3 at(float i) {
            i = mod(i + 0.01, 5.0);
            return i < 1.0 ? c0.rgb : i < 2.0 ? c1.rgb : i < 3.0 ? c2.rgb : i < 4.0 ? c3.rgb : c4.rgb;
        }
        bool within(vec2 a, vec4 r) { return a.x >= r.x && a.x < r.y && a.y >= r.z && a.y < r.z + r.w; }
        // Tuned to what looked right on the phone, square by square in the color test: orange
        // (hue 25) is 255,64,0, pink (300) is 255,0,160 and purple (270) is 176,0,255. The phone's
        // own yellow, green and blue are sent as they are, and its white is 255,216,160.
        vec3 back(vec3 c, float level) {
            float hi = max(0.001, max(c.r, max(c.g, c.b))), lo = min(c.r, min(c.g, c.b)) / hi;
            vec3 o = (c / hi - lo) / max(0.001, 1.0 - lo); // the hue alone, at full strength
            if (o.b < 0.004 && o.g < o.r) o.g = pow(o.g, mix(1.58, 1.0, smoothstep(0.42, 0.78, o.g)));
            else if (o.g < 0.004) {
                float u = o.b > o.r ? o.r : 2.0 - o.b; // 0 blue, 1 magenta, 2 red
                o = vec3(min(1.0, u < 0.5 ? 1.38 * u : 0.69 + (u - 0.5) * 1.24), 0.0,
                         u < 0.75 ? 1.0 : u < 1.0 ? 1.0 - (u - 0.75) * 1.492 : 0.627 * (2.0 - u));
            }
            o = mix(o, mix(vec3(1.0), vec3(1.0, 0.847, 0.627), lo * lo), lo);
            return o / max(o.r, max(o.g, o.b)) * level * hi;
        }
        // Small lines that belong together stay in one stripe: a stripe's edge would cut them in
        // two. These are the line under the top bar with its feet, the ticks and hooks by the date and the clock.
        float whole(float x, float y) {
            return y >= 26.0 && y < 32.0 ? 31.5 : y >= 48.0 && y < 52.0 ? 50.5 : y >= 57.0 && y < 62.0 && (x < 25.0 || x >= 107.0) ? 57.5
                 : y >= 69.0 && y < 76.0 ? 72.5 : y >= 111.0 && y < 116.0 ? 113.5 : y;
        }
        void main() {
            vec4 s = texture2D(source, qt_TexCoord0);
            vec2 a = qt_TexCoord0 * vec2(128.0, 160.0);
            float level = min(1.0, max(s.r, max(s.g, s.b)) / peak);
            vec2 at0 = qt_TexCoord0;
            if (lines > 0.5 && kind > 0.5 && kind < 1.5) at0.y = whole(a.x, floor(a.y)) / 160.0;
            float p = fract(dot(vec3(at0, 1.0), place) + shift + 0.0001) * 5.0;
            vec3 c = kind < 0.5 ? c0.rgb : kind < 1.5 ? at(floor(p)) : mix(at(floor(p)), at(floor(p) + 1.0), fract(p));
            float gap = 1.0;
            vec4 r = within(a, row0) ? row0 : within(a, row1) ? row1 : within(a, row2) ? row2 : vec4(0.0);
            if (r.w > 0.0 && level > 0.06) { // not the near-black behind the letters
                float band = (r.w + 1.0) / 5.0, y = a.y - r.z, i = floor(y / band);
                if (solid < 0.5 && y - i * band > band - 1.0) gap = 0.0;
                if (kind > 0.5 && kind < 1.5) c = at(floor(i + shift * 5.0));
            }
            float d = distance(a, vec2(64.0, 92.0)) - ring;
            float glow = mix(light.x, light.y, 1.0 - smoothstep(-8.0, 0.0, d)) + light.z * exp(-d * d / 130.0);
            vec3 o = kind > 2.5 ? s.rgb : undo > 0.5 && level > 0.06 ? back(c, level) : c * level;
            o = min(o * gap * glow, vec3(1.0));
            gl_FragColor = vec4(o, max(s.a, max(o.r, max(o.g, o.b)))) * qt_Opacity;
        }"
}

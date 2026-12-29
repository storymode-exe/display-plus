import QtQuick 2.6
import "looks.js" as Looks

// Recolors what it is given and keeps its light and dark, so the dim circuit
// lines stay dim. Used as a layer effect over the whole 128x160 screen.
ShaderEffect {
    property string look
    property color mine: "white"
    property real peak: 1
    property real shift
    // One run of the small stripes: how tall, and where one starts. As drawn, the clock's.
    property real tall: 30
    property real start: 77
    readonly property bool plain: !Looks.moves(look)
    property color c0: plain ? mine : Looks.STRIPES[0]
    property color c1: Looks.STRIPES[1]
    property color c2: Looks.STRIPES[2]
    property color c3: Looks.STRIPES[3]
    property color c4: Looks.STRIPES[4]
    // With gaps, the date, the clock and AM/PM are each cut into five as the phone's own
    // rainbow cuts them, with a dark row between. Lines, icons and the top bar stay whole:
    // a gap would swallow them. Each is x from, x to, y from, height; a call has other rows.
    property bool ringing
    property bool letters // whether the phone's letters are in the picture
    readonly property bool cut: look === "gaps" && letters
    readonly property vector4d none: Qt.vector4d(0, 0, 0, 0)
    property vector4d row0: !cut ? none : ringing ? Qt.vector4d(0, 128, 53, 30) : Qt.vector4d(25, 105, 53, 15)
    property vector4d row1: !cut ? none : ringing ? Qt.vector4d(0, 128, 92, 15) : Qt.vector4d(9, 119, 77, 30)
    property vector4d row2: !cut || ringing ? none : Qt.vector4d(55, 73, 114, 12)
    // 0 one color, 1 stripes, 2 smooth
    property real kind: plain ? 0 : look === "stripes" || look === "gaps" || look === "wide" ? 1 : 2
    // Where in the rainbow a point is.
    property vector3d place: look === "stripes" || look === "gaps" ? Qt.vector3d(0, 160 / tall, -start / tall)
                           : look === "across" ? Qt.vector3d(1, 0, 0) : Qt.vector3d(0, 1, 0)
    fragmentShader: "
        #ifdef GL_ES
        precision highp float;
        #endif
        varying vec2 qt_TexCoord0;
        uniform sampler2D source;
        uniform float qt_Opacity;
        uniform vec4 c0; uniform vec4 c1; uniform vec4 c2; uniform vec4 c3; uniform vec4 c4;
        uniform float kind; uniform float peak; uniform float shift;
        uniform vec3 place;
        uniform vec4 row0; uniform vec4 row1; uniform vec4 row2;
        vec3 at(float i) {
            i = mod(i + 0.01, 5.0);
            return i < 1.0 ? c0.rgb : i < 2.0 ? c1.rgb : i < 3.0 ? c2.rgb : i < 4.0 ? c3.rgb : c4.rgb;
        }
        bool within(vec2 a, vec4 r) { return a.x >= r.x && a.x < r.y && a.y >= r.z && a.y < r.z + r.w; }
        void main() {
            vec4 s = texture2D(source, qt_TexCoord0);
            float level = min(1.0, max(s.r, max(s.g, s.b)) / peak);
            float p = fract(dot(vec3(qt_TexCoord0, 1.0), place) + shift + 0.0001) * 5.0;
            vec3 c = kind < 0.5 ? c0.rgb : kind < 1.5 ? at(floor(p)) : mix(at(floor(p)), at(floor(p) + 1.0), fract(p));
            vec2 a = qt_TexCoord0 * vec2(128.0, 160.0);
            vec4 r = within(a, row0) ? row0 : within(a, row1) ? row1 : within(a, row2) ? row2 : vec4(0.0);
            if (r.w > 0.0 && level > 0.06) { // not the near-black behind the letters
                float band = (r.w + 1.0) / 5.0, y = a.y - r.z, i = floor(y / band);
                c = y - i * band > band - 1.0 ? vec3(0.0) : at(floor(i + shift * 5.0));
            }
            gl_FragColor = vec4(c * level, s.a) * qt_Opacity;
        }"
}

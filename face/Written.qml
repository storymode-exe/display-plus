import QtQuick 2.6

// One of the phone's small texts again, in the phone's own lettering but solid.
// Its letters are drawn by the phone's own file, four times as large, and brought
// down with a firm edge, a little wider so that the thicker strokes stay apart.
Item {
    id: written
    property var part: null
    property Component glyph
    property string family
    property color ink: "white"
    // AM and PM are the phone's smallest letters: there is room for them to be larger.
    readonly property bool period: !!part && part.glyphs === "period"
    readonly property bool status: !!part && part.glyphs === "status"
    readonly property real zoom: period ? 1.45 : 1
    property real wide: status ? 1.5 : period ? 1.35 : 1.4
    property real weight: status ? 0.26 : period ? 0.28 : 0.3
    readonly property var form: part ? part._face : null
    readonly property int cells: form ? part.cells : 0
    visible: !!part && part.visible
    width: part ? Math.ceil(part.width * zoom) : 1; height: part ? Math.ceil(part.height * zoom) : 1

    Item {
        id: large
        width: written.width * 4; height: written.height * 4
        Repeater {
            model: written.cells
            Loader {
                x: (index * written.form.step * written.zoom + written.form.x - 0.5) * 4; y: written.form.y * written.zoom * 4
                sourceComponent: written.glyph
                transform: Scale { xScale: written.wide }
                onLoaded: {
                    item.color = "white"
                    item.pixelSize = Qt.binding(function () { return written.form ? written.form.size * written.zoom * 4 : 4 })
                    item.yScale = Qt.binding(function () { return written.form ? written.form.yScale : 1 })
                    item.weight = Qt.binding(function () { return written.weight * 4 })
                    item.family = Qt.binding(function () { return written.family })
                    // Its zero has a stroke through it that fills up when small. Its O has none.
                    item.text = Qt.binding(function () { return written.part ? String(written.part._shown).charAt(index).replace("0", "O") : "" })
                }
            }
        }
    }
    ShaderEffect {
        anchors.fill: parent
        property variant source: ShaderEffectSource { sourceItem: large; hideSource: true; smooth: true }
        property color ink: written.ink
        property size texel: Qt.size(1 / large.width, 1 / large.height)
        fragmentShader: "
            varying highp vec2 qt_TexCoord0;
            uniform sampler2D source;
            uniform highp vec2 texel;
            uniform lowp float qt_Opacity;
            uniform lowp vec4 ink;
            void main() {
                highp vec2 p = qt_TexCoord0;
                lowp float a = (texture2D(source, p + texel * vec2(-1.0, -1.0)).a + texture2D(source, p + texel * vec2(1.0, -1.0)).a
                              + texture2D(source, p + texel * vec2(-1.0, 1.0)).a + texture2D(source, p + texel * vec2(1.0, 1.0)).a) * 0.25;
                gl_FragColor = ink * smoothstep(0.2, 0.6, a) * qt_Opacity;
            }"
    }
}

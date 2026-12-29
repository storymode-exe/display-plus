.pragma library
// What the outer screen can look like. Colors are kept as "#rrggbb" text.
var VIEW = "/desktop/lipstick-jolla-home/aux_display_view"
var PHONE_COLOR = "/desktop/lipstick-jolla-home/aux_display_color"
var STOCK = "/usr/share/feature-commodore/auxdisplay/AuxDisplay.qml"
var KEYS = "/apps/harbour-displayplus/"

// The phone's own choices, with the brightest channel of each, so that a new
// color comes out equally bright whichever one the phone is set to.
var PHONE = {
    red: ["Red", "#eb0000"], orange: ["Orange", "#ff6800"], yellow: ["Yellow", "#f5c000"], green: ["Green", "#18c418"],
    blue: ["Blue", "#00b4fb"], white: ["White", "#ffd8a0"], rainbow: ["Rainbow", "#ffffff"]
}
var STRIPES = ["#eb0000", "#ff6800", "#f5c000", "#18c418", "#00b4fb"]

var LOOKS = [
    ["original", "Original"],
    ["stripes", "All-over stripes"], ["down", "Rainbow Horizontal"], ["across", "Rainbow Vertical"],
    ["mine", "My color"]
]

// Colors for the board's lines on their own.
var LINES = [["same", "Same as the rest"], ["mine", "My color"]]

// The color test's pages.
var TESTS = [["off", "Off"], ["hues", "All hues"], ["warm", "Pinks to yellows"], ["cool", "Yellows to purples"], ["strength", "Strengths of My color"]]
function tested(v) { v = String(v); for (var i = 0; i < TESTS.length; ++i) if (TESTS[i][0] === v) return v; return v === "on" ? "hues" : "off" }
function hex(v, other) { v = String(v); return /^#[0-9a-fA-F]{6}$/.test(v) ? v : other }
// Choices from earlier versions that have since moved.
function now(look) { return look === "gaps" ? "stripes" : look === "wide" ? "down" : hex(look, "") !== "" ? "mine" : String(look) }
// The color itself: until 0.6 there were ready-made ones, kept as the look.
function own(look, mine, other) { return full(hex(look, "") !== "" ? look : mine, other) }
// A color of the person's own, always at full brightness: dimmer ones can't be read.
function full(v, other) {
    var h = hex(v, other), c = [1, 3, 5].map(function (i) { return parseInt(h.substr(i, 2), 16) }), hi = Math.max(c[0], c[1], c[2])
    return hi === 0 ? "#ffffff" : "#" + c.map(function (n) { var t = Math.round(n * 255 / hi).toString(16); return t.length < 2 ? "0" + t : t }).join("")
}
// What to send the outer screen for a color, as [red, green, blue, warmth], 0 to 1. The screen shows dark
// green far lighter than a PC does, and blue nearly full from very little. Tuned to what looked right on
// the phone, square by square: orange (hue 30) is 255,64,0, pink (300) is 255,0,160 and purple (270) 176,0,255.
// The phone's own colors land at hue 0, 38, 53, 120 and 197. Its white is 255,216,160.
function sent(h) {
    var c = [1, 3, 5].map(function (i) { return parseInt(h.substr(i, 2), 16) / 255 })
    var hi = Math.max(c[0], c[1], c[2]) || 1, lo = Math.min(c[0], c[1], c[2]) / hi
    var o = c.map(function (v) { return lo > 0.999 ? 1 : (v / hi - lo) / (1 - lo) }), r = o[0], g = o[1], b = o[2], t
    if (lo <= 0.999) {
        if (b < 0.004 && r >= g) g = Math.pow(g, 2)
        else if (b < 0.004) { t = Math.max(0, Math.min(1, (r - 0.4) / 0.5)); r = Math.pow(r, 1 + 1.05 * t * t * (3 - 2 * t)) }
        else if (g < 0.004) {
            t = b > r ? r : 2 - b // 0 blue, 1 magenta, 2 red
            r = Math.min(1, t < 0.5 ? 1.38 * t : 0.69 + (t - 0.5) * 1.24)
            b = t < 0.75 ? 1 : t < 1 ? 1 - (t - 0.75) * 1.492 : 0.627 * Math.pow(2 - t, 1.6)
        }
    }
    // Paler: toward white, and only the palest toward the phone's own, warmer white.
    t = lo * lo
    var white = [1, 1 - 0.153 * t, 1 - 0.373 * t]
    o = [r, g, b].map(function (v, n) { return v * (1 - lo) + white[n] * lo })
    hi = Math.max(o[0], o[1], o[2])
    t = Math.max(0, Math.min(1, (r - 0.6) / 0.3))
    return [o[0] / hi, o[1] / hi, o[2] / hi, t * (1 - lo)]
}
function moves(look) { return look === "stripes" || look === "down" || look === "across" }
function name(look) { for (var i = 0; i < LOOKS.length; ++i) if (LOOKS[i][0] === look) return LOOKS[i][1]; return "" }
function peak(phone) {
    var h = (PHONE[phone] || PHONE.rainbow)[1]
    return Math.max(parseInt(h.substr(1, 2), 16), parseInt(h.substr(3, 2), 16), parseInt(h.substr(5, 2), 16)) / 255
}

// Whether a notification is a text or chat message. Sailfish no longer gives its
// own messages a category, so go by their icon and sound; other programs may
// still use the category. Voicemail and message errors are not messages.
function isMessage(category, icon, sound) {
    if (/voicemail/.test(category + icon) || /messaging\.(error|authorization)/.test(category)) return false
    return /^x-nemo\.messaging\./.test(category) || /icon-[a-z]+-(sms|chat|message)/.test(icon) || /(^|,)(sms|chat)(_exists)?(,|$)/.test(sound)
}

// Whether it is a missed call, which is known by its icon in the same way.
function isMissedCall(category, icon) { return /^x-nemo\.call\.missed/.test(category) || /icon-[a-z]+-missed-call/.test(icon) }

// Pixel art: one string a row, # is lit.
var ENVELOPE = ["###############", "##...........##", "#.#.........#.#", "#..#.......#..#", "#...#.....#...#", "#....#...#....#",
                "#...#.###.#...#", "#..#.......#..#", "#.#.........#.#", "##...........##", "###############"]
// An arrow turned back above a receiver on its hook.
var MISSED = ["..####.......", "..##......#..", "..#.#....#...", "..#..#..#....", "......##.....", ".............",
              "..#########..", ".###########.", "#####...#####", "####.....####", ".##.......##."]
var RINGING = ["#..#...........#..#", "..#.............#..", ".#...#########...#.", "#...###########...#", "#..#####...#####..#", "#..####.....####..#", "....##.......##....", "...................",
               "......#######......", ".....#########.....", "....###########...."]
var BELL = [".....#.....", "...#####...", "..#.....#..", "..#.....#..", "..#.....#..", "..#.....#..", "..#.....#..",
            ".#.......#.", "###########", "...........", "....###...."]
var BOLT = ["....##.", "...##..", "...##..", "..##...", "..##...", ".######", "######.", "...##..", "...##..", "..##...", "..##...", ".##....", ".#.....", "#......"]
var APPS = ["####...####", "#..#...#..#", "#..#...#..#", "####...####", "...........", "...........", "...........",
            "####...####", "#..#...#..#", "#..#...#..#", "####...####"]
var CALENDAR = ["..#.....#..", "###########", "###########", "#.........#", "#.#.#.#.#.#", "#.........#", "#.#.#.#.#.#",
                "#.........#", "#.#.#.....#", "#.........#", "###########"]
var DIGITS = {
    "0": [".###.", "#...#", "#...#", "#...#", "#...#", "#...#", ".###."], "1": ["..#..", ".##..", "..#..", "..#..", "..#..", "..#..", ".###."],
    "2": [".###.", "#...#", "....#", "..##.", ".#...", "#....", "#####"], "3": [".###.", "#...#", "....#", "..##.", "....#", "#...#", ".###."],
    "4": ["...#.", "..##.", ".#.#.", "#..#.", "#####", "...#.", "...#."], "5": ["#####", "#....", "####.", "....#", "....#", "#...#", ".###."],
    "6": [".###.", "#....", "#....", "####.", "#...#", "#...#", ".###."], "7": ["#####", "....#", "...#.", "..#..", "..#..", "..#..", "..#.."],
    "8": [".###.", "#...#", "#...#", ".###.", "#...#", "#...#", ".###."], "9": [".###.", "#...#", "#...#", ".####", "....#", "....#", ".###."],
    "+": [".....", "..#..", "..#..", "#####", "..#..", "..#..", "....."]
}
function digits(n) {
    return number(n > 99 ? "99+" : String(n))
}
function number(s) {
    var out = []
    for (var y = 0; y < 7; ++y) {
        var row = []
        for (var i = 0; i < s.length; ++i) row.push(DIGITS[s[i]][y])
        out.push(row.join("."))
    }
    return out
}
// The lit runs of some pixel art, as [x, y, width].
function runs(rows) {
    var out = []
    for (var y = 0; y < rows.length; ++y) {
        var re = /#+/g, m
        while ((m = re.exec(rows[y]))) out.push([m.index, y, m[0].length])
    }
    return out
}

// What fits of a line, passing by one letter a tick: it rests on the start a while each time.
function passing(text, most, tick) {
    if (text.length <= most) return text
    var at = Math.max(0, tick % (text.length + 8) - 5)
    return (text + "   " + text).substr(at, most)
}
// The two lines for a caller. A long number alone is split before its last seven digits.
function caller(name, number) {
    if (name !== "") return [name, number]
    if (number === "") return ["HIDDEN", "NUMBER"]
    var m = number.length <= 9 ? null : /^(.*?)[ -]*((?:\d[ -]?){6}\d)$/.exec(number)
    return m && m[1] !== "" ? [m[1], m[2]] : [number, ""]
}
function words(v) { return v === undefined || v === null ? "" : v.join ? v.join(", ") : String(v) }
// Players give milliseconds, but the phone's own Media app shares its lengths a thousand times too small.
function seconds(v, player) {
    v = Number(v) || 0
    return Math.round(/jolla-mediaplayer/.test(player) && v < 36000 ? v : v / 1000)
}
function under(track, which) {
    var a = track.artist, b = track.album
    return which === "album" ? b || a : which === "both" && a && b ? a + " - " + b : a || b
}
function clock(s) {
    s = Math.max(0, s)
    function two(n) { return (n < 10 ? "0" : "") + n }
    var h = Math.floor(s / 3600), m = Math.floor(s / 60) % 60
    return (h ? h + ":" + two(m) : m) + ":" + two(s % 60)
}
function bar(i, beat) { return 1 + Math.floor((2 + Math.sin(beat * 0.9 + i * 1.7) + Math.sin(beat * 0.53 + i * i * 0.8)) * 1.24) }

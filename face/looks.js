.pragma library
// What the outer screen can look like. Colors are kept as "#rrggbb" text.
var VIEW = "/desktop/lipstick-jolla-home/aux_display_view"
var PHONE_COLOR = "/desktop/lipstick-jolla-home/aux_display_color"
var STOCK = "/usr/share/feature-commodore/auxdisplay/AuxDisplay.qml"
var KEYS = "/apps/harbour-originalplus/"

// The phone's own choices, with the brightest channel of each, so that a new
// color comes out equally bright whichever one the phone is set to.
var PHONE = {
    red: ["Red", "#eb0000"], orange: ["Orange", "#ff6800"], yellow: ["Yellow", "#f5c000"], green: ["Green", "#18c418"],
    blue: ["Blue", "#00b4fb"], white: ["White", "#ffd8a0"], rainbow: ["Rainbow", "#ffffff"]
}
var STRIPES = ["#eb0000", "#ff6800", "#f5c000", "#18c418", "#00b4fb"]

var LOOKS = [
    ["original", "Original"],
    ["stripes", "All-over stripes"], ["wide", "Wide stripes"], ["down", "Rainbow down"], ["across", "Rainbow across"],
    ["#ffb000", "Amber"], ["#ff5a3c", "Coral"], ["#ff4fa0", "Pink"], ["#ff28e0", "Magenta"], ["#b050ff", "Purple"],
    ["#9a90ff", "Lavender"], ["#5a50ff", "C64 blue"], ["#30a0ff", "Sky"], ["#00f0ff", "Cyan"], ["#00d8a8", "Teal"],
    ["#70ffb0", "Mint"], ["#a0ff20", "Lime"], ["#e8ff50", "Lemon"], ["#ffffff", "Bright white"],
    ["mine", "My color"]
]

// Colors for the board's lines on their own.
var LINES = [["same", "Same as the rest"], ["#ff2020", "Red"], ["#ff8000", "Orange"], ["#ffe000", "Yellow"], ["#20d020", "Green"], ["#2060ff", "Blue"]]
    .concat(LOOKS.filter(function (l) { return l[0].charAt(0) === "#" })).concat([["mine", "My color"]])

function hex(v, other) { v = String(v); return /^#[0-9a-fA-F]{6}$/.test(v) ? v : other }
function moves(look) { return look === "stripes" || look === "wide" || look === "down" || look === "across" }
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

// Pixel art: one string a row, # is lit.
var ENVELOPE = ["###############", "##...........##", "#.#.........#.#", "#..#.......#..#", "#...#.....#...#", "#....#...#....#",
                "#...#.###.#...#", "#..#.......#..#", "#.#.........#.#", "##...........##", "###############"]
var BELL = [".....#.....", "...#####...", "..#.....#..", "..#.....#..", "..#.....#..", "..#.....#..", "..#.....#..",
            ".#.......#.", "###########", "...........", "....###...."]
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
    var s = n > 99 ? "99+" : String(n), out = []
    for (var y = 0; y < 7; ++y) {
        var row = []
        for (var i = 0; i < s.length; ++i) row.push(DIGITS[s[i]][y])
        out.push(row.join("."))
    }
    return out
}
// Digits of seven thick segments, 7 by 12, for a battery number that is easy to read.
var SEGMENTS = { "0": "abcdef", "1": "bc", "2": "abged", "3": "abgcd", "4": "fgbc", "5": "afgcd", "6": "afgedc", "7": "abc", "8": "abcdefg", "9": "abcdfg", "-": "g" }
function segments(ch) {
    var on = SEGMENTS[ch] || "", out = []
    function has(s) { return on.indexOf(s) >= 0 }
    for (var y = 0; y < 12; ++y) {
        var row = ""
        for (var x = 0; x < 7; ++x) {
            var bar = y < 2 ? "a" : y > 9 ? "d" : y === 5 || y === 6 ? "g" : ""
            var left = x < 2 && y > 0 && y < 11 && has(y < 6 ? "f" : "e"), right = x > 4 && y > 0 && y < 11 && has(y < 6 ? "b" : "c")
            row += left || right || bar && x > 0 && x < 6 && has(bar) ? "#" : "."
        }
        out.push(row)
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

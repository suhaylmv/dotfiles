import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

// Standalone coding font comparator (launched via ~/.local/bin/font-compare).
// Discovers installed monospace/coding fonts via Qt.fontFamilies() and compares
// 1-4 fonts side by side using Zed Insomnia (dark) and One Light palettes.
ShellRoot {
    id: root

    // theme state (defaults to dark: Zed Insomnia editor + Excalibur chrome)
    property bool darkMode: true
    readonly property color bg:           darkMode ? "#0F1015" : "#EEF2F7"
    readonly property color surface:      darkMode ? "#15171D" : "#FFFFFF"
    readonly property color editorBg:     darkMode ? "#07080B" : "#FAFBFC"
    readonly property color overlay:      darkMode ? "#20232B" : "#DCE3EC"
    readonly property color fg:           darkMode ? "#A1BDCE" : "#334155"
    readonly property color fgStrong:     darkMode ? "#E8ECF9" : "#0F172A"
    readonly property color muted:        darkMode ? "#7A8494" : "#64748B"
    readonly property color accent:       darkMode ? "#92C6F0" : "#2563EB"
    readonly property color textOnAccent: darkMode ? "#0B0C10" : "#FFFFFF"
    readonly property color green:        darkMode ? "#B9E29D" : "#15803D"

    // syntax palette (Insomnia dark / One Light)
    readonly property string synKw:      darkMode ? "#FFCAFF" : "#A626A4"
    readonly property string synFn:      darkMode ? "#9ED0F2" : "#4078F2"
    readonly property string synType:    darkMode ? "#E8DBBD" : "#B07219"
    readonly property string synStr:     darkMode ? "#BAEDC4" : "#388E3C"
    readonly property string synNum:     darkMode ? "#FFC0B9" : "#C2410C"
    readonly property string synOp:      darkMode ? "#89DCEB" : "#0284C7"
    readonly property string synParam:   darkMode ? "#EBA0AC" : "#BE185D"
    readonly property string synComment: darkMode ? "#7F849C" : "#7B8494"
    readonly property string synText:    darkMode ? "#E8ECF9" : "#1F2937"
    readonly property string synGutter:  darkMode ? "#4F546A" : "#94A3B8"

    readonly property string uiFont: "Readex Pro"

    // viewer controls
    property int fontSize: 16
    property real lineHeight: 1.65
    property bool forceBold: false
    property bool forceItalic: false
    property bool showAllVariants: false
    property string activeTab: "go"
    property string customText: "// Type or paste your own code here to compare live across all columns\n"
        + "func compare(fonts []string, size int) (best string, ok bool) {\n"
        + "    for i, f := range fonts {\n"
        + "        if f != \"\" && size >= 12 && size <= 24 {\n"
        + "            return f, true // 0O 1lI {} [] () => !== ->\n"
        + "        }\n"
        + "    }\n"
        + "    return \"\", false\n"
        + "}"

    // shared vertical scroll position for synchronized panes
    property real sharedScrollY: 0
    property bool syncingScroll: false

    // font discovery & selection
    property var availableFonts: []
    property var selectedFonts: []
    property string copiedFont: ""

    readonly property var preferredOrder: [
        "JetBrainsMono Nerd Font",
        "BlexMono Nerd Font",
        "GeistMono Nerd Font",
        "CommitMono Nerd Font",
        "MonaspiceNe Nerd Font",
        "MonaspiceAr Nerd Font",
        "MonaspiceXe Nerd Font",
        "MonaspiceRn Nerd Font",
        "MonaspiceKr Nerd Font",
        "FiraCode Nerd Font",
        "Hack Nerd Font",
        "Iosevka Nerd Font",
        "JetBrains Mono"
    ]

    function loadFonts() {
        const all = Qt.fontFamilies()
        const seen = {}
        const curated = []

        for (let i = 0; i < all.length; i++) {
            const name = all[i]
            if (seen[name]) continue
            const lower = name.toLowerCase()
            const isCoding = lower.indexOf("mono") !== -1
                || lower.indexOf("code") !== -1
                || lower.indexOf("hack") !== -1
                || lower.indexOf("iosevka") !== -1
                || lower.indexOf("monaspice") !== -1
                || lower.indexOf("blex") !== -1
                || lower.indexOf("geist") !== -1
                || lower.indexOf("commit") !== -1
                || lower.indexOf("maple") !== -1
                || lower.indexOf("victor") !== -1
                || lower.indexOf("caskaydia") !== -1
                || lower.indexOf("jetbrains") !== -1
            if (!isCoding) continue
            if (!showAllVariants) {
                if (lower.indexOf("propo") !== -1) continue
                if (lower.indexOf("nerd font mono") !== -1) continue
                if (/\b(nf|nfm|nfp)\b/.test(lower)) continue
                if (/\b(thin|extralight|light|medium|semibold|extrabold|black|text|nl)\b/.test(lower)) continue
                if (lower.indexOf("iosevka ") !== -1 && lower !== "iosevka nerd font") continue
            }
            seen[name] = true
            curated.push(name)
        }

        curated.sort(function(a, b) {
            const ia = preferredOrder.indexOf(a)
            const ib = preferredOrder.indexOf(b)
            if (ia !== -1 && ib !== -1) return ia - ib
            if (ia !== -1) return -1
            if (ib !== -1) return 1
            return a < b ? -1 : (a > b ? 1 : 0)
        })

        availableFonts = curated

        // preserve valid selections or pick up to 3 defaults
        const kept = []
        for (let i = 0; i < selectedFonts.length; i++) {
            if (curated.indexOf(selectedFonts[i]) !== -1) kept.push(selectedFonts[i])
        }
        if (kept.length > 0) {
            selectedFonts = kept
        } else {
            const defaults = []
            for (let i = 0; i < curated.length && defaults.length < 3; i++) {
                defaults.push(curated[i])
            }
            selectedFonts = defaults
        }
    }

    function toggleFont(name) {
        const idx = selectedFonts.indexOf(name)
        const next = selectedFonts.slice()
        if (idx !== -1) {
            if (next.length <= 1) return
            next.splice(idx, 1)
        } else {
            if (next.length >= 4) next.shift()
            next.push(name)
        }
        selectedFonts = next
    }

    function shortLabel(name) {
        return name
            .replace(" Nerd Font", "")
            .replace("MonaspiceNe", "Monaspace Neon")
            .replace("MonaspiceAr", "Monaspace Argon")
            .replace("MonaspiceXe", "Monaspace Xenon")
            .replace("MonaspiceRn", "Monaspace Radon")
            .replace("MonaspiceKr", "Monaspace Krypton")
    }

    function copyFamily(name) {
        copiedFont = name
        copyProc.command = ["wl-copy", name]
        copyProc.running = true
        copiedReset.restart()
    }

    Process {
        id: copyProc
    }

    Timer {
        id: copiedReset
        interval: 1500
        onTriggered: root.copiedFont = ""
    }

    // helpers for StyledText syntax highlighting (avoids HTML <pre> overriding font.family)
    function esc(s) {
        return s
            .replace(/&/g, "&amp;")
            .replace(/</g, "&lt;")
            .replace(/>/g, "&gt;")
            .replace(/ /g, "&nbsp;")
    }
    function c(color, text) { return "<font color=\"" + color + "\">" + esc(text) + "</font>" }
    function ci(color, text) { return "<i><font color=\"" + color + "\">" + esc(text) + "</font></i>" }
    function cb(color, text) { return "<b><font color=\"" + color + "\">" + esc(text) + "</font></b>" }
    function line(num, body) {
        const pad = num < 10 ? " " + num : "" + num
        return c(synGutter, pad + "  ") + body
    }

    function buildSample(tab) {
        const kw = synKw, fn = synFn, ty = synType, st = synStr
        const nm = synNum, op = synOp, pm = synParam, cm = synComment, tx = synText

        if (tab === "go") {
            return [
                line(1,  c(kw, "package") + " " + c(tx, "cache")),
                line(2,  ""),
                line(3,  c(kw, "import") + " (" + c(st, "\"context\"") + "; " + c(st, "\"time\"") + ")"),
                line(4,  ""),
                line(5,  ci(cm, "// Entry stores a cached value with an expiry timestamp.")),
                line(6,  c(kw, "type") + " " + c(ty, "Entry") + "[" + c(ty, "T") + " " + ci(kw, "any") + "] " + c(kw, "struct") + " {"),
                line(7,  "    " + c(fn, "Value") + "     " + c(ty, "T")),
                line(8,  "    " + c(fn, "ExpiresAt") + " " + c(ty, "time.Time")),
                line(9,  "}"),
                line(10, ""),
                line(11, c(kw, "func") + " (" + c(pm, "s") + " *" + c(ty, "Store") + "[" + c(ty, "T") + "]) " + c(fn, "Get") + "(" + c(pm, "ctx") + " " + c(ty, "context.Context") + ", " + c(pm, "key") + " " + ci(kw, "string") + ") (" + c(ty, "T") + ", " + ci(kw, "bool") + ") {"),
                line(12, "    " + c(tx, "item") + ", " + c(tx, "ok") + " " + c(op, ":=") + " " + c(pm, "s") + "." + c(fn, "items") + "[" + c(pm, "key") + "]"),
                line(13, "    " + c(kw, "if") + " " + c(op, "!") + c(tx, "ok") + " " + c(op, "||") + " " + c(tx, "time") + "." + c(fn, "Now") + "()." + c(fn, "After") + "(" + c(tx, "item") + "." + c(fn, "ExpiresAt") + ") {"),
                line(14, "        " + c(kw, "var") + " " + c(tx, "zero") + " " + c(ty, "T")),
                line(15, "        " + c(kw, "return") + " " + c(tx, "zero") + ", " + c(nm, "false")),
                line(16, "    }"),
                line(17, "    " + c(tx, "ttl") + " " + c(op, ":=") + " " + c(nm, "1024") + " * " + c(tx, "time") + "." + c(nm, "Millisecond") + " " + ci(cm, "// 0O 1lI")),
                line(18, "    " + c(kw, "if") + " " + c(pm, "ctx") + "." + c(fn, "Err") + "() " + c(op, "!=") + " " + c(nm, "nil") + " " + c(op, "&&") + " " + c(tx, "ttl") + " " + c(op, ">=") + " " + c(nm, "0") + " {"),
                line(19, "        " + c(kw, "return") + " " + c(tx, "item") + "." + c(fn, "Value") + ", " + c(nm, "true")),
                line(20, "    }"),
                line(21, "    " + c(kw, "return") + " " + c(tx, "item") + "." + c(fn, "Value") + ", " + c(nm, "true")),
                line(22, "}")
            ].join("<br>")
        }

        if (tab === "ts") {
            return [
                line(1,  c(kw, "type") + " " + c(ty, "Result") + "&lt;" + c(ty, "T") + ", " + c(ty, "E") + " " + c(op, "=") + " " + c(ty, "Error") + "&gt; " + c(op, "=") + " { " + c(fn, "ok") + ": " + c(nm, "true") + "; " + c(fn, "data") + ": " + c(ty, "T") + " } | { " + c(fn, "ok") + ": " + c(nm, "false") + "; " + c(fn, "err") + ": " + c(ty, "E") + " };"),
                line(2,  ""),
                line(3,  ci(cm, "// Fetch JSON with retry backoff and strict status validation.")),
                line(4,  c(kw, "export async function") + " " + c(fn, "fetchJson") + "&lt;" + c(ty, "T") + "&gt;(" + c(pm, "url") + ": " + ci(kw, "string") + ", " + c(pm, "retries") + " " + c(op, "=") + " " + c(nm, "3") + "): " + c(ty, "Promise") + "&lt;" + c(ty, "Result") + "&lt;" + c(ty, "T") + "&gt;&gt; {"),
                line(5,  "  " + c(kw, "for") + " (" + c(kw, "let") + " " + c(tx, "attempt") + " " + c(op, "=") + " " + c(nm, "0") + "; " + c(tx, "attempt") + " " + c(op, "<=") + " " + c(pm, "retries") + "; " + c(tx, "attempt") + c(op, "++") + ") {"),
                line(6,  "    " + c(kw, "const") + " " + c(tx, "res") + " " + c(op, "=") + " " + c(kw, "await") + " " + c(fn, "fetch") + "(" + c(pm, "url") + ", { " + c(fn, "headers") + ": { " + c(st, "'Accept'") + ": " + c(st, "'application/json'") + " } });"),
                line(7,  "    " + c(kw, "if") + " (" + c(tx, "res") + "." + c(fn, "status") + " " + c(op, "===") + " " + c(nm, "200") + " " + c(op, "&&") + " " + c(tx, "res") + "." + c(fn, "ok") + ") {"),
                line(8,  "      " + c(kw, "const") + " " + c(tx, "data") + " " + c(op, "=") + " (" + c(kw, "await") + " " + c(tx, "res") + "." + c(fn, "json") + "()) " + c(kw, "as") + " " + c(ty, "T") + ";"),
                line(9,  "      " + c(kw, "return") + " { " + c(fn, "ok") + ": " + c(nm, "true") + ", " + c(fn, "data") + " };"),
                line(10, "    }"),
                line(11, "    " + c(kw, "if") + " (" + c(tx, "attempt") + " " + c(op, "!==") + " " + c(pm, "retries") + ") {"),
                line(12, "      " + c(kw, "await") + " " + c(kw, "new") + " " + c(ty, "Promise") + "(" + c(pm, "r") + " " + c(op, "=>") + " " + c(fn, "setTimeout") + "(" + c(pm, "r") + ", " + c(nm, "150") + " * " + c(nm, "2") + " ** " + c(tx, "attempt") + "));"),
                line(13, "    }"),
                line(14, "  }"),
                line(15, "  " + c(kw, "const") + " " + c(tx, "msg") + " " + c(op, "=") + " " + c(st, "`Failed after ${retries + 1} attempts (0O / 1lI)`") + ";"),
                line(16, "  " + c(kw, "return") + " { " + c(fn, "ok") + ": " + c(nm, "false") + ", " + c(fn, "err") + ": " + c(kw, "new") + " " + c(ty, "Error") + "(" + c(tx, "msg") + ") };"),
                line(17, "}")
            ].join("<br>")
        }

        if (tab === "py") {
            return [
                line(1,  c(kw, "from") + " " + c(ty, "dataclasses") + " " + c(kw, "import") + " " + c(fn, "dataclass")),
                line(2,  c(kw, "from") + " " + c(ty, "pathlib") + " " + c(kw, "import") + " " + c(ty, "Path")),
                line(3,  ""),
                line(4,  c(nm, "@dataclass") + "(" + c(pm, "frozen") + c(op, "=") + c(nm, "True") + ")"),
                line(5,  c(kw, "class") + " " + c(ty, "FontScore") + ":"),
                line(6,  "    " + c(fn, "family") + ": " + ci(kw, "str")),
                line(7,  "    " + c(fn, "clarity") + ": " + ci(kw, "float")),
                line(8,  "    " + c(fn, "has_icons") + ": " + ci(kw, "bool") + " " + c(op, "=") + " " + c(nm, "True")),
                line(9,  ""),
                line(10, c(kw, "def") + " " + c(fn, "rank_fonts") + "(" + c(pm, "items") + ": " + ci(kw, "list") + "[" + c(ty, "FontScore") + "], " + c(pm, "min_score") + ": " + ci(kw, "float") + " " + c(op, "=") + " " + c(nm, "0.85") + ") " + c(op, "->") + " " + ci(kw, "list") + "[" + ci(kw, "str") + "]:"),
                line(11, "    " + c(st, "\"\"\"Return families meeting threshold, sorted best-first.\"\"\"")),
                line(12, "    " + c(tx, "eligible") + " " + c(op, "=") + " ["),
                line(13, "        " + c(tx, "f") + " " + c(kw, "for") + " " + c(tx, "f") + " " + c(kw, "in") + " " + c(pm, "items")),
                line(14, "        " + c(kw, "if") + " " + c(tx, "f") + "." + c(fn, "clarity") + " " + c(op, ">=") + " " + c(pm, "min_score") + " " + c(kw, "and") + " " + c(tx, "f") + "." + c(fn, "family") + " " + c(op, "!=") + " " + c(st, "\"\"")),
                line(15, "    ]"),
                line(16, "    " + ci(cm, "# Check 0O 1lI, underscores_like_this, and [brackets]")),
                line(17, "    " + c(tx, "ranked") + " " + c(op, "=") + " " + c(fn, "sorted") + "(" + c(tx, "eligible") + ", " + c(pm, "key") + c(op, "=") + c(kw, "lambda") + " " + c(pm, "x") + ": (-" + c(pm, "x") + "." + c(fn, "clarity") + ", " + c(pm, "x") + "." + c(fn, "family") + "))"),
                line(18, "    " + c(kw, "return") + " [" + c(tx, "f") + "." + c(fn, "family") + " " + c(kw, "for") + " " + c(tx, "f") + " " + c(kw, "in") + " " + c(tx, "ranked") + "]")
            ].join("<br>")
        }

        if (tab === "nix") {
            return [
                line(1,  "{ " + c(pm, "pkgs") + ", " + c(pm, "lib") + ", ... }:"),
                line(2,  ""),
                line(3,  c(kw, "let")),
                line(4,  "  " + c(tx, "codingFonts") + " " + c(op, "=") + " " + c(kw, "with") + " " + c(pm, "pkgs") + "." + c(fn, "nerd-fonts") + "; ["),
                line(5,  "    " + c(tx, "blex-mono") + "     " + ci(cm, "# IBM Plex Mono + Nerd Font glyphs")),
                line(6,  "    " + c(tx, "geist-mono") + "    " + ci(cm, "# Vercel geometric monospace")),
                line(7,  "    " + c(tx, "monaspace") + "     " + ci(cm, "# GitHub texture-healing family")),
                line(8,  "    " + c(tx, "commit-mono") + "   " + ci(cm, "# Neutral smart-kerning mono")),
                line(9,  "  ];"),
                line(10, c(kw, "in")),
                line(11, "{"),
                line(12, "  " + c(fn, "networking") + "." + c(fn, "hostName") + " " + c(op, "=") + " " + c(st, "\"excalibur\"") + ";"),
                line(13, "  " + c(fn, "fonts") + "." + c(fn, "packages") + " " + c(op, "=") + " " + c(tx, "codingFonts") + " " + c(op, "++") + " [ " + c(pm, "pkgs") + "." + c(fn, "jetbrains-mono") + " ];"),
                line(14, ""),
                line(15, "  " + c(fn, "programs") + "." + c(fn, "hyprland") + "." + c(fn, "enable") + " " + c(op, "=") + " " + c(nm, "true") + ";"),
                line(16, "  " + c(fn, "system") + "." + c(fn, "stateVersion") + " " + c(op, "=") + " " + c(st, "\"25.11\"") + ";"),
                line(17, "}")
            ].join("<br>")
        }

        // ligatures, confusing chars, weights & nerd font icons
        return [
            cb(ty, "Ambiguous characters"),
            c(tx, "0O o0  1lI |!  rn m  vv w  S5 Z2 B8  ` ' \" , . ; :"),
            "",
            cb(ty, "Ligatures & operators"),
            c(op, "->  =>  <-  <=>  ==>  <==  !=  !==  ==  ===  <=  >="),
            c(op, "|>  <|  ::  :=  ..  ...  &&  ||  ??  ?:  /* */  //"),
            "",
            cb(ty, "Brackets & punctuation"),
            c(tx, "func(a[0], { k: \"v\" }) -> map[string]*Node<T>"),
            "",
            cb(ty, "Weights & italics"),
            c(tx, "Regular: The quick brown fox jumps over 1234567890"),
            ci(tx, "Italic:  The quick brown fox jumps over 1234567890"),
            cb(tx, "Bold:    The quick brown fox jumps over 1234567890"),
            "<b><i><font color=\"" + tx + "\">" + esc("BoldIt:  The quick brown fox jumps over 1234567890") + "</font></i></b>",
            "",
            cb(ty, "Nerd Font icons & terminal prompt"),
            // nf-linux-nixos, nf-seti-go, nf-seti-typescript, nf-dev-python, nf-fa-folder_open, nf-pl-branch
            c(fn, "\uf313 ") + c(tx, "nix  ") + c(ty, "\ue627 ") + c(tx, "go  ") + c(fn, "\ue628 ") + c(tx, "ts  ") + c(st, "\ue73c ") + c(tx, "py  ") + c(kw, "\uf07c ") + c(tx, "dir  ") + c(nm, "\ue0a0 ") + c(tx, "main"),
            // nf-fa-check, nf-fa-times, nf-fa-warning, nf-fa-bell, nf-fa-terminal, nf-fa-lock
            c(st, "\uf00c ") + c(tx, "ok   ") + c(nm, "\uf00d ") + c(tx, "err ") + c(ty, "\uf071 ") + c(tx, "warn ") + c(fn, "\uf0f3 ") + c(tx, "bell ") + c(op, "\uf120 ") + c(tx, "term ") + c(kw, "\uf023 ") + c(tx, "lock"),
            "",
            // nf-linux-nixos, nf-pl-branch, nf-fa-plus, nf-fa-clock_o
            c(fn, "\uf313 ~/repos/rice/dotfiles") + "  " + c(st, "\ue0a0 main") + " " + c(ty, "\uf067 1") + "  " + c(cm, "\uf017 14:05"),
            c(kw, "\u276f ") + c(tx, "nixos-rebuild build --flake ./nixos#excalibur")
        ].join("<br>")
    }

    Component.onCompleted: loadFonts()

    FloatingWindow {
        id: win
        title: "Font Compare"
        implicitWidth: 1440
        implicitHeight: 880
        color: root.bg
        visible: true

        // exit quickshell cleanly when the window is closed
        property bool initialized: false
        Component.onCompleted: initialized = true
        onVisibleChanged: if (initialized && !visible) Qt.quit()

        Shortcut {
            sequence: "Escape"
            onActivated: Qt.quit()
        }
        Shortcut {
            sequence: "Ctrl+="
            onActivated: root.fontSize = Math.min(28, root.fontSize + 1)
        }
        Shortcut {
            sequence: "Ctrl+-"
            onActivated: root.fontSize = Math.max(10, root.fontSize - 1)
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 14
            spacing: 10

            // top toolbar: title, language tabs, typography controls, theme toggle
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: toolbarRow.implicitHeight + 16
                radius: 14
                color: root.surface
                border.width: 1
                border.color: root.overlay

                RowLayout {
                    id: toolbarRow
                    anchors.fill: parent
                    anchors.margins: 8
                    spacing: 10

                    Text {
                        text: "Font Compare"
                        font.family: root.uiFont
                        font.pixelSize: 15
                        font.weight: Font.Bold
                        color: root.fgStrong
                        leftPadding: 6
                        rightPadding: 4
                    }

                    // sample language tabs
                    Row {
                        spacing: 4
                        Repeater {
                            model: [
                                { id: "go", label: "Go" },
                                { id: "ts", label: "TypeScript" },
                                { id: "py", label: "Python" },
                                { id: "nix", label: "Nix" },
                                { id: "glyphs", label: "Ligatures & Icons" },
                                { id: "custom", label: "Scratchpad" }
                            ]
                            Rectangle {
                                required property var modelData
                                readonly property bool active: root.activeTab === modelData.id
                                height: 30
                                width: tabLbl.implicitWidth + 20
                                radius: 9
                                color: active ? root.accent : (tabHover.containsMouse ? root.overlay : "transparent")
                                Text {
                                    id: tabLbl
                                    anchors.centerIn: parent
                                    text: parent.modelData.label
                                    font.family: root.uiFont
                                    font.pixelSize: 13
                                    font.weight: parent.active ? Font.DemiBold : Font.Medium
                                    color: parent.active ? root.textOnAccent : root.fg
                                }
                                MouseArea {
                                    id: tabHover
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        root.activeTab = parent.modelData.id
                                        root.sharedScrollY = 0
                                    }
                                }
                            }
                        }
                    }

                    Item { Layout.fillWidth: true }

                    // font size stepper + Ghostty/Zed presets
                    Row {
                        spacing: 4
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "Size"
                            font.family: root.uiFont
                            font.pixelSize: 12
                            color: root.muted
                            rightPadding: 2
                        }
                        Rectangle {
                            width: 26; height: 28; radius: 7
                            color: sizeDecMa.containsMouse ? root.overlay : root.bg
                            border.width: 1; border.color: root.overlay
                            Text { anchors.centerIn: parent; text: "-"; font.family: root.uiFont; font.pixelSize: 14; color: root.fgStrong }
                            MouseArea {
                                id: sizeDecMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                onClicked: root.fontSize = Math.max(10, root.fontSize - 1)
                            }
                        }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            width: 34
                            horizontalAlignment: Text.AlignHCenter
                            text: root.fontSize + "px"
                            font.family: root.uiFont
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                            color: root.fgStrong
                        }
                        Rectangle {
                            width: 26; height: 28; radius: 7
                            color: sizeIncMa.containsMouse ? root.overlay : root.bg
                            border.width: 1; border.color: root.overlay
                            Text { anchors.centerIn: parent; text: "+"; font.family: root.uiFont; font.pixelSize: 14; color: root.fgStrong }
                            MouseArea {
                                id: sizeIncMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                onClicked: root.fontSize = Math.min(28, root.fontSize + 1)
                            }
                        }
                        Rectangle {
                            height: 28; width: 46; radius: 7
                            color: root.fontSize === 13 ? root.overlay : "transparent"
                            border.width: 1; border.color: root.overlay
                            Text { anchors.centerIn: parent; text: "Term"; font.family: root.uiFont; font.pixelSize: 11; color: root.fg }
                            MouseArea {
                                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                onClicked: { root.fontSize = 13; root.lineHeight = 1.35 }
                            }
                        }
                        Rectangle {
                            height: 28; width: 40; radius: 7
                            color: root.fontSize === 17 ? root.overlay : "transparent"
                            border.width: 1; border.color: root.overlay
                            Text { anchors.centerIn: parent; text: "Zed"; font.family: root.uiFont; font.pixelSize: 11; color: root.fg }
                            MouseArea {
                                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                onClicked: { root.fontSize = 17; root.lineHeight = 1.71 }
                            }
                        }
                    }

                    // line height stepper
                    Row {
                        spacing: 4
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "LH"
                            font.family: root.uiFont
                            font.pixelSize: 12
                            color: root.muted
                            leftPadding: 4; rightPadding: 2
                        }
                        Rectangle {
                            width: 24; height: 28; radius: 7
                            color: lhDecMa.containsMouse ? root.overlay : root.bg
                            border.width: 1; border.color: root.overlay
                            Text { anchors.centerIn: parent; text: "-"; font.family: root.uiFont; font.pixelSize: 14; color: root.fgStrong }
                            MouseArea {
                                id: lhDecMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                onClicked: root.lineHeight = Math.max(1.1, Math.round((root.lineHeight - 0.1) * 100) / 100)
                            }
                        }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            width: 34
                            horizontalAlignment: Text.AlignHCenter
                            text: root.lineHeight.toFixed(2)
                            font.family: root.uiFont
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                            color: root.fgStrong
                        }
                        Rectangle {
                            width: 24; height: 28; radius: 7
                            color: lhIncMa.containsMouse ? root.overlay : root.bg
                            border.width: 1; border.color: root.overlay
                            Text { anchors.centerIn: parent; text: "+"; font.family: root.uiFont; font.pixelSize: 14; color: root.fgStrong }
                            MouseArea {
                                id: lhIncMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                onClicked: root.lineHeight = Math.min(2.1, Math.round((root.lineHeight + 0.1) * 100) / 100)
                            }
                        }
                    }

                    // bold / italic / theme toggles
                    Row {
                        spacing: 4
                        Rectangle {
                            width: 28; height: 28; radius: 7
                            color: root.forceBold ? root.accent : root.bg
                            border.width: 1; border.color: root.forceBold ? root.accent : root.overlay
                            Text {
                                anchors.centerIn: parent
                                text: "B"
                                font.family: root.uiFont; font.pixelSize: 13; font.weight: Font.Bold
                                color: root.forceBold ? root.textOnAccent : root.fg
                            }
                            MouseArea {
                                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                onClicked: root.forceBold = !root.forceBold
                            }
                        }
                        Rectangle {
                            width: 28; height: 28; radius: 7
                            color: root.forceItalic ? root.accent : root.bg
                            border.width: 1; border.color: root.forceItalic ? root.accent : root.overlay
                            Text {
                                anchors.centerIn: parent
                                text: "I"
                                font.family: root.uiFont; font.pixelSize: 13; font.italic: true
                                color: root.forceItalic ? root.textOnAccent : root.fg
                            }
                            MouseArea {
                                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                onClicked: root.forceItalic = !root.forceItalic
                            }
                        }
                        Rectangle {
                            height: 28; width: themeLbl.implicitWidth + 18; radius: 7
                            color: root.bg
                            border.width: 1; border.color: root.overlay
                            Text {
                                id: themeLbl
                                anchors.centerIn: parent
                                text: root.darkMode ? "Light" : "Dark"
                                font.family: root.uiFont; font.pixelSize: 12; font.weight: Font.Medium
                                color: root.fgStrong
                            }
                            MouseArea {
                                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                onClicked: root.darkMode = !root.darkMode
                            }
                        }
                    }
                }
            }

            // font picker chip bar (pick 1-4 fonts to compare side by side)
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: chipCol.implicitHeight + 16
                radius: 14
                color: root.surface
                border.width: 1
                border.color: root.overlay

                ColumnLayout {
                    id: chipCol
                    anchors.fill: parent
                    anchors.margins: 8
                    spacing: 6

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Text {
                            text: "Compare (" + root.selectedFonts.length + "/4 selected — click to toggle)"
                            font.family: root.uiFont
                            font.pixelSize: 12
                            color: root.muted
                            leftPadding: 4
                        }

                        Item { Layout.fillWidth: true }

                        Rectangle {
                            height: 24; width: varLbl.implicitWidth + 14; radius: 7
                            color: root.showAllVariants ? root.overlay : "transparent"
                            border.width: 1; border.color: root.overlay
                            Text {
                                id: varLbl
                                anchors.centerIn: parent
                                text: root.showAllVariants ? "All variants" : "Main variants"
                                font.family: root.uiFont; font.pixelSize: 11
                                color: root.fg
                            }
                            MouseArea {
                                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    root.showAllVariants = !root.showAllVariants
                                    root.loadFonts()
                                }
                            }
                        }
                    }

                    Flow {
                        Layout.fillWidth: true
                        spacing: 6

                        Repeater {
                            model: root.availableFonts
                            Rectangle {
                                required property string modelData
                                readonly property bool picked: root.selectedFonts.indexOf(modelData) !== -1
                                height: 28
                                width: chipTxt.implicitWidth + 20
                                radius: 9
                                color: picked ? root.accent : (chipMa.containsMouse ? root.overlay : root.bg)
                                border.width: 1
                                border.color: picked ? root.accent : root.overlay

                                Text {
                                    id: chipTxt
                                    anchors.centerIn: parent
                                    text: root.shortLabel(parent.modelData)
                                    font.family: root.uiFont
                                    font.pixelSize: 12
                                    font.weight: parent.picked ? Font.DemiBold : Font.Normal
                                    color: parent.picked ? root.textOnAccent : root.fgStrong
                                }

                                MouseArea {
                                    id: chipMa
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.toggleFont(parent.modelData)
                                }
                            }
                        }
                    }
                }
            }

            // editable input bar when Scratchpad tab is active
            Rectangle {
                visible: root.activeTab === "custom"
                Layout.fillWidth: true
                implicitHeight: 112
                radius: 14
                color: root.editorBg
                border.width: 1
                border.color: root.accent

                Flickable {
                    anchors.fill: parent
                    anchors.margins: 10
                    contentWidth: width
                    contentHeight: customEdit.contentHeight
                    clip: true

                    TextEdit {
                        id: customEdit
                        width: parent.width
                        text: root.customText
                        color: root.fgStrong
                        selectionColor: root.accent
                        selectedTextColor: root.textOnAccent
                        font.family: root.selectedFonts.length > 0 ? root.selectedFonts[0] : "monospace"
                        font.pixelSize: 13
                        wrapMode: TextEdit.Wrap
                        onTextChanged: if (root.customText !== text) root.customText = text
                    }
                }
            }

            // side-by-side comparison columns
            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 10

                Repeater {
                    model: root.selectedFonts

                    Rectangle {
                        id: pane
                        required property string modelData
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: 16
                        color: root.editorBg
                        border.width: 1
                        border.color: root.overlay
                        clip: true

                        ColumnLayout {
                            anchors.fill: parent
                            spacing: 0

                            // column header
                            Rectangle {
                                Layout.fillWidth: true
                                implicitHeight: 44
                                color: root.surface

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.leftMargin: 14
                                    anchors.rightMargin: 10
                                    spacing: 8

                                    Column {
                                        Layout.fillWidth: true
                                        spacing: 1
                                        Text {
                                            text: root.shortLabel(pane.modelData)
                                            font.family: root.uiFont
                                            font.pixelSize: 14
                                            font.weight: Font.Bold
                                            color: root.fgStrong
                                            elide: Text.ElideRight
                                            width: parent.width
                                        }
                                        Text {
                                            text: pane.modelData
                                            font.family: root.uiFont
                                            font.pixelSize: 11
                                            color: root.muted
                                            elide: Text.ElideRight
                                            width: parent.width
                                        }
                                    }

                                    Rectangle {
                                        height: 26
                                        width: copyTxt.implicitWidth + 16
                                        radius: 7
                                        readonly property bool justCopied: root.copiedFont === pane.modelData
                                        color: justCopied ? root.green : (copyMa.containsMouse ? root.overlay : root.bg)
                                        border.width: 1
                                        border.color: justCopied ? root.green : root.overlay

                                        Text {
                                            id: copyTxt
                                            anchors.centerIn: parent
                                            text: parent.justCopied ? "Copied" : "Copy name"
                                            font.family: root.uiFont
                                            font.pixelSize: 11
                                            font.weight: Font.Medium
                                            color: parent.justCopied ? root.textOnAccent : root.fg
                                        }
                                        MouseArea {
                                            id: copyMa
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: root.copyFamily(pane.modelData)
                                        }
                                    }

                                    Rectangle {
                                        visible: root.selectedFonts.length > 1
                                        width: 26; height: 26; radius: 7
                                        color: rmMa.containsMouse ? root.overlay : "transparent"
                                        Text {
                                            anchors.centerIn: parent
                                            text: "\u00d7"
                                            font.family: root.uiFont
                                            font.pixelSize: 16
                                            color: root.muted
                                        }
                                        MouseArea {
                                            id: rmMa
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: root.toggleFont(pane.modelData)
                                        }
                                    }
                                }

                                Rectangle {
                                    anchors.left: parent.left
                                    anchors.right: parent.right
                                    anchors.bottom: parent.bottom
                                    height: 1
                                    color: root.overlay
                                }
                            }

                            // code preview viewport (synchronized vertical scroll)
                            Flickable {
                                id: flick
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                contentWidth: Math.max(width, sampleText.implicitWidth + 28)
                                contentHeight: sampleText.implicitHeight + 28
                                boundsBehavior: Flickable.StopAtBounds
                                clip: true

                                onContentYChanged: {
                                    if (!root.syncingScroll) {
                                        root.syncingScroll = true
                                        root.sharedScrollY = contentY
                                        root.syncingScroll = false
                                    }
                                }

                                Connections {
                                    target: root
                                    function onSharedScrollYChanged() {
                                        const maxScroll = Math.max(0, flick.contentHeight - flick.height)
                                        const target = Math.min(root.sharedScrollY, maxScroll)
                                        if (Math.abs(flick.contentY - target) > 0.5) {
                                            flick.contentY = target
                                        }
                                    }
                                }

                                Text {
                                    id: sampleText
                                    x: 14
                                    y: 14
                                    text: root.activeTab === "custom" ? root.customText : root.buildSample(root.activeTab)
                                    textFormat: root.activeTab === "custom" ? Text.PlainText : Text.StyledText
                                    color: root.synText
                                    font.family: pane.modelData
                                    font.pixelSize: root.fontSize
                                    font.weight: root.forceBold ? Font.Bold : Font.Normal
                                    font.italic: root.forceItalic
                                    lineHeight: root.lineHeight
                                    lineHeightMode: Text.ProportionalHeight
                                    renderType: Text.NativeRendering
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

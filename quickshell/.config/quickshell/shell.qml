// Bar, wallpaper, dashboard panel, notification popups, volume/brightness OSD,
// launcher, clipboard history, keybind cheat sheet, left/right balance.
//   qs ipc call panel toggle | open | close | toggleDnd
//   qs ipc call theme reload
//   qs ipc call osd brightness | volume
//   qs ipc call launcher toggle | power | close
//   qs ipc call wallpaper reload
//   qs ipc call clipboard toggle | close
//   qs ipc call keybinds toggle | close
//   qs ipc call balance toggle | close | set <dB>
//   qs ipc call media playPause | next | previous | cycle | prevPlayer
//   qs ipc call recording reload
import Quickshell

ShellRoot {
    Background {}
    Bar {}
    Panel {}
    Popups {}
    Osd {}
    LauncherWindow {}
    ClipboardWindow {}
    KeybindsWindow {}
    BalanceWindow {}
}

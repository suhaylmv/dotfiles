pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// CPU, memory, storage and network for the bar. CPU every 3s, memory and Wi-Fi
// signal every 5s, read straight from /proc (FileView: no process per read).
// Root partition storage comes from `df` once a minute. Network info comes from
// iwctl (Wi-Fi) + sysfs (Ethernet) + ip, refreshed on link/IP changes
// (`ip monitor link address`), plus once a minute as a fallback.
Singleton {
    id: root

    // ---- memory (/proc/meminfo; "used" = total - available, like Waybar) ----
    property real memTotal: 0         // GiB
    property real memUsed: 0
    readonly property int memPercent: memTotal > 0 ? Math.round(memUsed / memTotal * 100) : 0

    FileView {
        id: meminfo
        path: "/proc/meminfo"
        onLoaded: {
            const t = text()
            const kb = name => parseInt((t.match(new RegExp("^" + name + ":\\s+(\\d+)", "m")) || [0, 0])[1])
            const total = kb("MemTotal")
            root.memTotal = total / 1048576
            root.memUsed = (total - kb("MemAvailable")) / 1048576
        }
    }

    // ---- storage (root partition via `df`) ----
    property real diskTotal: 0        // GiB
    property real diskFree: 0

    Process {
        id: disk
        command: ["df", "-k", "--output=size,avail", "/"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                const line = text.trim().split("\n")[1]
                if (!line) return
                const f = line.trim().split(/\s+/)
                root.diskTotal = (parseInt(f[0]) || 0) / 1048576
                root.diskFree = (parseInt(f[1]) || 0) / 1048576
            }
        }
    }

    // ---- CPU: share of non-idle time since the last read (/proc/stat) ----
    property int cpu: 0               // percent
    property var last: null

    FileView {
        id: stat
        path: "/proc/stat"
        onLoaded: {
            // first line: cpu  user nice system idle iowait irq softirq steal
            const v = text().split("\n")[0].trim().split(/\s+/).slice(1, 9).map(Number)
            const idle = v[3] + v[4]
            const total = v.reduce((a, b) => a + b, 0)
            if (root.last && total > root.last.total)
                root.cpu = Math.round(100 * (1 - (idle - root.last.idle) / (total - root.last.total)))
            root.last = { idle: idle, total: total }
        }
    }

    // ---- network (iwd for Wi-Fi, systemd-networkd / sysfs for Ethernet) ----
    property string netType: "none"   // "wifi" | "ethernet" | "none"
    property string ssid: ""
    property int signal: 0            // percent
    property string ifname: ""
    property string ip: ""

    // -100 dBm = 0%, -40 dBm or better = 100%
    function dbmToPct(dbm) {
        return Math.round(100 - 100 * (-40 - Math.min(-40, Math.max(-100, dbm))) / 60)
    }

    Process {
        id: net
        // two sections: hardware interfaces (Wi-Fi via iwctl, wired via sysfs)
        // and global IPv4 addresses. Real NICs have /sys/class/net/<dev>/device,
        // which skips virtual interfaces (lo, docker0, veth*, bridges).
        command: ["sh", "-c",
            "for d in /sys/class/net/*; do " +
            "  dev=${d##*/}; " +
            "  if [ -d \"$d/wireless\" ] || [ -d \"$d/phy80211\" ]; then " +
            "    echo \"WIFI:$dev\"; iwctl station \"$dev\" show 2>/dev/null; " +
            "  elif [ -d \"$d/device\" ] && [ \"$(cat \"$d/operstate\" 2>/dev/null)\" = \"up\" ]; then " +
            "    echo \"ETH:$dev\"; " +
            "  fi; " +
            "done; echo ===NET===; " +
            "ip -4 -o addr show scope global"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                const clean = text.replace(/\x1b\[[0-9;?]*[A-Za-z]/g, "")
                const [ifaceRaw, addrRaw] = clean.split("===NET===\n")
                const addrs = (addrRaw || "").split("\n").filter(l => l)
                // "3: wlan0    inet 192.168.1.5/24 brd ..."
                const ipFor = iface => {
                    const a = addrs.find(l => l.split(/\s+/)[1] === iface)
                    return a ? a.split(/\s+/)[3].split("/")[0] : ""
                }

                // 1. Wired Ethernet / USB tether (preferred if both are up)
                for (const line of (ifaceRaw || "").split("\n")) {
                    if (!line.startsWith("ETH:")) continue
                    const dev = line.slice(4).trim()
                    const ip = ipFor(dev)
                    if (!ip) continue
                    root.netType = "ethernet"
                    root.ifname = dev
                    root.ssid = ""
                    root.ip = ip
                    return
                }

                // 2. Wi-Fi via standalone iwd
                for (const block of (ifaceRaw || "").split(/^WIFI:/m).slice(1)) {
                    const dev = block.split("\n")[0].trim()
                    const state = (block.match(/^\s*State\s+(\S+)/m) || [])[1]
                    if (state !== "connected") continue
                    const ssidM = block.match(/^\s*Connected network\s+(.+?)\s*$/m)
                    const rssiM = block.match(/^\s*RSSI\s+(-?\d+)/m)
                    root.netType = "wifi"
                    root.ifname = dev
                    root.ssid = ssidM ? ssidM[1] : ""
                    if (rssiM) root.signal = root.dbmToPct(parseFloat(rssiM[1]))
                    root.ip = ipFor(dev)
                    wireless.reload()
                    return
                }

                root.netType = "none"
                root.ifname = ""
                root.ssid = ""
                root.ip = ""
            }
        }
    }

    // Live signal of the connected Wi-Fi interface from /proc/net/wireless
    FileView {
        id: wireless
        path: "/proc/net/wireless"
        onLoaded: {
            if (root.netType !== "wifi") return
            // "wlp2s0: 0000   70.  -40.  -256  ..."
            const line = text().split("\n").find(l => l.trim().startsWith(root.ifname + ":"))
            if (!line) return
            const dbm = parseFloat(line.split(/\s+/).filter(f => f)[3])
            if (isNaN(dbm) || dbm >= 0) return
            root.signal = root.dbmToPct(dbm)
        }
    }

    // `ip monitor` prints a line on any link or address change (covers both
    // iwd Wi-Fi and systemd-networkd wired/USB interfaces); debounce per burst
    Process {
        id: monitor
        command: ["ip", "monitor", "link", "address"]
        running: true
        stdout: SplitParser { onRead: _ => netSoon.restart() }
        onExited: monitorRestart.start()
    }
    Timer { id: monitorRestart; interval: 5000; onTriggered: { monitor.running = true; netSoon.restart() } }
    Timer { id: netSoon; interval: 500; onTriggered: net.running = true }

    Timer {
        interval: 3000; running: true; repeat: true
        onTriggered: stat.reload()
    }
    Timer {
        interval: 5000; running: true; repeat: true
        onTriggered: { meminfo.reload(); wireless.reload() }
    }
    Timer {
        // storage refresh + network fallback, in case a change slipped past the monitor
        interval: 60000; running: true; repeat: true
        onTriggered: { net.running = true; disk.running = true }
    }
}

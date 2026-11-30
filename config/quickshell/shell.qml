import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Services.Notifications
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Qt5Compat.GraphicalEffects
import "./components"

ShellRoot {
    id: root

    property string configPath: Quickshell.env("HOME") + "/.config/quickshell"
    property string homePath: Quickshell.env("HOME")
    property string wallpaperPath: homePath + "/Pictures/Wallpapers"
    property string cachePath: homePath + "/.cache"
    property string statePath: configPath + "/state"

    // Prefer the external monitor (main display at 0,0) over the built-in eDP panel
    readonly property var primaryScreen: {
        var screens = Quickshell.screens
        if (!screens || screens.length === 0) return null
        for (var i = 0; i < screens.length; i++) {
            var name = screens[i].name || ""
            if (!name.startsWith("eDP") && screens[i].x === 0 && screens[i].y === 0)
                return screens[i]
        }
        for (var j = 0; j < screens.length; j++) {
            var name2 = screens[j].name || ""
            if (!name2.startsWith("eDP"))
                return screens[j]
        }
        for (var k = 0; k < screens.length; k++) {
            if (screens[k].x === 0 && screens[k].y === 0)
                return screens[k]
        }
        return screens[0]
    }

    property bool dashboardVisible: false
    property bool musicVisible: false
    property bool launcherVisible: false
    property bool wifiVisible: false
    property bool btVisible: false
    property bool notifVisible: false
    property bool calendarVisible: false

    property bool notifDnd: false
    property int notifUnreadCount: 0
    property var toastQueue: []
    readonly property alias notifModel: notifServer.trackedNotifications
    readonly property int notifCount: notifServer.trackedNotifications.values.length

    property bool osdVisible: false
    property string osdType: "volume"
    property int osdValue: 0
    property bool osdMuted: false
    property var pfpFiles: []
    property string searchTerm: ""
    property string appFilterMode: "all"
    property var appList: []
    property var appUsage: ({})
    property var appFavorites: ({})
    property var filteredApps: {
        var source = appList
        var usage = appUsage
        var favs = appFavorites
        if (appFilterMode === "pinned") {
            source = source.filter(function(entry) { return Boolean(favs[entry.name]) })
        } else if (appFilterMode === "frequent") {
            source = source.filter(function(entry) { return (usage[entry.name] || 0) > 0 })
        }
        if (searchTerm !== "") {
            var result = []
            for (var i = 0; i < source.length; i++) {
                var entry = source[i]
                if (entry.name.toLowerCase().includes(searchTerm) || entry.exec.toLowerCase().includes(searchTerm)) {
                    result.push(entry)
                }
            }
            source = result
        }
        var sorted = source.slice().sort(function(a, b) {
            var favA = favs[a.name] ? 1 : 0
            var favB = favs[b.name] ? 1 : 0
            if (favB !== favA) return favB - favA
            var countA = usage[a.name] || 0
            var countB = usage[b.name] || 0
            if (countB !== countA) return countB - countA
            return a.name.localeCompare(b.name)
        })
        return sorted
    }
    property int selectedIndex: 0
    property int activeTab: 0
    property string wallSearchTerm: ""
    property var wallpaperList: []
    property var filteredWallpapers: {
        if (wallSearchTerm === "") return wallpaperList
        var result = []
        for (var i = 0; i < wallpaperList.length; i++) {
            if (wallpaperList[i].name.toLowerCase().includes(wallSearchTerm)) {
                result.push(wallpaperList[i])
            }
        }
        return result
    }
    property int wallSelectedIndex: 0
    property string currentWallpaper: ""
    property bool wallsLoaded: false
    property bool thumbsReady: false
    property bool walApplying: false
    property var wallpaperHashes: ({})

    property bool wifiEnabled: true
    property string wifiCurrentSSID: ""
    property int wifiSignal: 0
    property var wifiNetworks: []
    property var wifiScannedBuffer: []
    property var wifiSavedProfiles: ({})
    property bool wifiScanning: false
    property string wifiPasswordSSID: ""
    property bool wifiConnecting: false
    property string wifiConnectingSSID: ""
    property string wifiError: ""

    property bool btEnabled: true
    property var btPairedDevices: []
    property var btAvailableDevices: []
    property bool btScanning: false
    property string btConnectingMAC: ""

    property color walBackground: "#1e1e2e"
    property color walForeground: "#cdd6f4"
    property color walColor1: "#f38ba8"
    property color walColor2: "#a6e3a1"
    property color walColor4: "#f9e2af"
    property color walColor5: "#89b4fa"
    property color walColor8: "#6c7086"
    property color walColor13: "#f5c2e7"

    property int savedGifIndex: 0

    property bool panelGraceActive: false
    property var hoveredPanels: ({})
    readonly property bool anyPanelVisible: dashboardVisible || musicVisible || launcherVisible || wifiVisible || btVisible || notifVisible || calendarVisible
    readonly property bool anyPanelHovered: Boolean(hoveredPanels.dashboard || hoveredPanels.music || hoveredPanels.launcher || hoveredPanels.wifi || hoveredPanels.bt || hoveredPanels.notif || hoveredPanels.calendar)
    readonly property bool anyPanelBusy: anyPanelHovered || wifiConnecting || wifiPasswordSSID !== "" || btScanning || btConnectingMAC !== "" || walApplying

    function notifyPanelOpened() {
        panelGraceActive = true
        panelGraceTimer.restart()
        panelAutoHideTimer.restart()
    }

    function touchPanelActivity() {
        if (anyPanelVisible && !anyPanelBusy) {
            panelAutoHideTimer.restart()
        }
    }

    function setPanelHover(name, isHovered) {
        var updated = ({})
        for (var k in hoveredPanels) updated[k] = hoveredPanels[k]
        updated[name] = isHovered
        hoveredPanels = updated
        if (!isHovered && anyPanelVisible && !anyPanelBusy) {
            panelAutoHideTimer.restart()
        }
    }

    function toggleLauncher() {
        launcherVisible = !launcherVisible
        if (launcherVisible) notifyPanelOpened()
    }

    function toggleDashboard() {
        dashboardVisible = !dashboardVisible
        if (dashboardVisible) {
            wifiVisible = false
            btVisible = false
            notifVisible = false
            notifyPanelOpened()
        }
    }

    function toggleMusic() {
        musicVisible = !musicVisible
        if (musicVisible) {
            calendarVisible = false
            notifyPanelOpened()
        }
    }

    function toggleCalendar() {
        calendarVisible = !calendarVisible
        if (calendarVisible) {
            musicVisible = false
            notifyPanelOpened()
        }
    }

    function toggleNotifications() {
        notifVisible = !notifVisible
        if (notifVisible) {
            wifiVisible = false
            btVisible = false
            dashboardVisible = false
            notifUnreadCount = 0
            notifyPanelOpened()
        }
    }

    function toggleWifi() {
        wifiVisible = !wifiVisible
        if (wifiVisible) {
            btVisible = false
            dashboardVisible = false
            notifVisible = false
            refreshWifi()
            notifyPanelOpened()
        }
    }

    function toggleWifiPower() {
        if (!wifiToggleProc.running) wifiToggleProc.running = true
    }

    function toggleBluetooth() {
        btVisible = !btVisible
        if (btVisible) {
            wifiVisible = false
            dashboardVisible = false
            notifVisible = false
            refreshBluetooth()
            notifyPanelOpened()
        }
    }

    function toggleBluetoothPower() {
        if (root.btEnabled) {
            if (!btToggleOffProc.running) btToggleOffProc.running = true
        } else {
            if (!btToggleOnProc.running) btToggleOnProc.running = true
        }
    }

    function closeAllPanels() {
        dashboardVisible = false
        musicVisible = false
        launcherVisible = false
        wifiVisible = false
        btVisible = false
        notifVisible = false
        calendarVisible = false
        hoveredPanels = ({})
    }

    function removeToast(notifId) {
        var next = []
        for (var i = 0; i < toastQueue.length; i++) {
            if (toastQueue[i].id !== notifId) next.push(toastQueue[i])
        }
        toastQueue = next
    }

    function clearAllNotifications() {
        toastQueue = []
        notifUnreadCount = 0
        var items = notifServer.trackedNotifications.values.slice()
        for (var i = 0; i < items.length; i++) {
            if (items[i]) items[i].dismiss()
        }
    }

    function showVolumeOsd() {
        if (!osdVolProc.running) osdVolProc.running = true
        else {
            osdVolProc.running = false
            osdVolProc.running = true
        }
    }

    function showBrightnessOsd() {
        if (!osdBrightProc.running) osdBrightProc.running = true
        else {
            osdBrightProc.running = false
            osdBrightProc.running = true
        }
    }

    NotificationServer {
        id: notifServer
        keepOnReload: true
        bodySupported: true
        bodyMarkupSupported: false
        actionsSupported: true
        imageSupported: true
        persistenceSupported: true

        onNotification: function(n) {
            n.tracked = true
            n.closed.connect(function() {
                root.removeToast(n.id)
            })
            if (!root.notifVisible) {
                root.notifUnreadCount += 1
            }
            if (!root.notifDnd && !root.notifVisible) {
                var list = root.toastQueue.slice()
                list.unshift({
                    id: n.id,
                    appName: n.appName,
                    summary: n.summary,
                    body: n.body,
                    urgency: n.urgency,
                    notif: n
                })
                if (list.length > 4) list = list.slice(0, 4)
                root.toastQueue = list
            }
        }
    }

    Timer {
        id: osdHideTimer
        interval: 1800
        repeat: false
        onTriggered: root.osdVisible = false
    }

    Process {
        id: osdVolProc
        command: ["bash", "-c", "vol=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null); muted=$(echo \"$vol\" | grep -q MUTED && echo 1 || echo 0); pct=$(echo \"$vol\" | awk '{printf \"%.0f\", $2 * 100}'); echo \"$pct|$muted\""]
        stdout: SplitParser {
            onRead: data => {
                var parts = data.trim().split("|")
                root.osdType = "volume"
                root.osdValue = parseInt(parts[0]) || 0
                root.osdMuted = parts.length > 1 && parts[1] === "1"
                root.osdVisible = true
                osdHideTimer.restart()
            }
        }
    }

    Process {
        id: osdBrightProc
        command: ["bash", root.homePath + "/.config/scripts/brightness.sh", "get"]
        stdout: SplitParser {
            onRead: data => {
                root.osdType = "brightness"
                root.osdValue = parseInt(data.trim()) || 0
                root.osdMuted = false
                root.osdVisible = true
                osdHideTimer.restart()
            }
        }
    }

    Timer {
        id: panelGraceTimer
        interval: 250
        repeat: false
        onTriggered: root.panelGraceActive = false
    }

    Timer {
        id: panelAutoHideTimer
        interval: 15000
        repeat: false
        running: root.anyPanelVisible && !root.anyPanelBusy
        onTriggered: root.closeAllPanels()
    }

    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (!root.anyPanelVisible || root.panelGraceActive) return
            if (event.name === "activewindow" || event.name === "activewindowv2" ||
                event.name === "workspace" || event.name === "workspacev2" ||
                event.name === "focusedmon" || event.name === "focusedmonv2") {
                root.closeAllPanels()
            }
        }
    }

    function refreshBluetooth() {
        root.btConnectingMAC = ""
        if (!btStatusProc.running) btStatusProc.running = true
    }

    function connectBt(mac) {
        root.btConnectingMAC = mac
        btActionProc.command = ["bash", "-c", "bluetoothctl trust \"$1\" >/dev/null 2>&1; bluetoothctl connect \"$1\" 2>&1", "_", mac]
        btActionProc.running = true
    }

    function disconnectBt(mac) {
        root.btConnectingMAC = mac
        btActionProc.command = ["bluetoothctl", "disconnect", mac]
        btActionProc.running = true
    }

    function pairBt(mac) {
        root.btConnectingMAC = mac
        btActionProc.command = ["bash", "-c", "bluetoothctl pair \"$1\" >/dev/null 2>&1; bluetoothctl trust \"$1\" >/dev/null 2>&1; bluetoothctl connect \"$1\" 2>&1", "_", mac]
        btActionProc.running = true
    }

    function forgetBt(mac) {
        btActionProc.command = ["bluetoothctl", "remove", mac]
        btActionProc.running = true
    }

    function refreshWifi(rescan) {
        if (rescan === undefined) rescan = true
        root.wifiError = ""
        if (root.wifiNetworks.length === 0) root.wifiScanning = true
        else if (rescan) root.wifiScanning = true
        if (!wifiStatusProc.running) wifiStatusProc.running = true
        if (!wifiCurrentProc.running) wifiCurrentProc.running = true
        if (!wifiSavedProc.running) wifiSavedProc.running = true
        if (rescan || root.wifiNetworks.length === 0) {
            root.wifiScannedBuffer = []
            wifiScanProc.useRescan = rescan
            if (!wifiScanProc.running) wifiScanProc.running = true
        }
    }

    function connectWifi(ssid, password) {
        root.wifiError = ""
        root.wifiConnecting = true
        root.wifiConnectingSSID = ssid
        var savedName = root.wifiSavedProfiles[ssid] || ""
        wifiConnectProc.ssid = ssid
        wifiConnectProc.password = password || ""
        wifiConnectProc.savedProfile = savedName
        wifiConnectProc.usedSaved = (password === "" || password === undefined) && savedName !== ""
        wifiConnectProc.running = true
    }

    function forgetWifi(ssid) {
        var savedName = root.wifiSavedProfiles[ssid] || ssid
        wifiForgetProc.profileName = savedName
        wifiForgetProc.running = true
    }

    function saveState(key, value) {
        saveStateProc.command = ["bash", "-c", "mkdir -p '" + statePath + "' && echo '" + value + "' > '" + statePath + "/" + key + "'"]
        saveStateProc.running = true
    }

    function loadState(key, callback) {
        loadStateProc.stateKey = key
        loadStateProc.callback = callback
        loadStateProc.command = ["cat", statePath + "/" + key]
        loadStateProc.running = true
    }

    Component.onCompleted: {
        initStateDir.running = true
    }

    Process {
        id: initStateDir
        command: ["mkdir", "-p", root.statePath]
        onExited: {
            walColorsProc.running = true
            appListProc.running = true
            loadUsageProc.running = true
            loadFavoritesProc.running = true
            currentWallProc.running = true
            thumbDirProc.running = true
            loadGifIndexProc.running = true
        }
    }

    Process {
        id: loadGifIndexProc
        command: ["bash", "-c", "cat '" + root.statePath + "/gif-index' 2>/dev/null || echo '0'"]
        stdout: SplitParser {
            onRead: data => {
                var idx = parseInt(data.trim())
                root.savedGifIndex = isNaN(idx) ? 0 : idx
            }
        }
    }

    Process {
        id: saveStateProc
    }

    Process {
        id: loadStateProc
        property string stateKey: ""
        property var callback: null
        stdout: SplitParser {
            onRead: data => {
                if (loadStateProc.callback) {
                    loadStateProc.callback(data.trim())
                }
            }
        }
    }

    function launchApp(app) {
        launchProc.command = ["bash", "-c", app.exec + " &"]
        launchProc.running = true
        var usage = appUsage
        var updated = {}
        for (var key in usage) updated[key] = usage[key]
        updated[app.name] = (updated[app.name] || 0) + 1
        appUsage = updated
        saveUsageProc.command = ["bash", "-c", "printf '%s' \"$1\" > \"$2\"", "_", JSON.stringify(updated), root.configPath + "/app_usage.json"]
        saveUsageProc.running = true
        root.launcherVisible = false
    }

    function toggleAppFavorite(appName) {
        var updated = ({})
        for (var k in appFavorites) {
            if (appFavorites[k]) updated[k] = true
        }
        if (updated[appName]) delete updated[appName]
        else updated[appName] = true
        appFavorites = updated
        saveFavoritesProc.command = ["bash", "-c", "printf '%s' \"$1\" > \"$2\"", "_", JSON.stringify(updated), root.configPath + "/app_favorites.json"]
        saveFavoritesProc.running = true
    }

    function runCustomCommand(cmd) {
        if (!cmd || cmd.trim() === "") return
        launchProc.command = ["bash", "-lc", cmd + " &"]
        launchProc.running = true
        root.launcherVisible = false
    }

    function applyWallpaper(wallpaper) {
        root.currentWallpaper = wallpaper.path
        root.walApplying = true
        applyWallProc.command = ["bash", "-c",
            "ln -sf '" + wallpaper.path + "' '" + root.wallpaperPath + "/current' && " +
            "awww img '" + wallpaper.path + "' --transition-type any --transition-duration 2 & " +
            "wal -i '" + wallpaper.path + "' -n -q && "+
            "sleep 0.3"
        ]
        applyWallProc.running = true
    }

    function applyRandomWallpaper() {
        var list = filteredWallpapers.length > 0 ? filteredWallpapers : wallpaperList
        if (list.length === 0) return
        var pool = list
        if (list.length > 1) {
            pool = list.filter(function(w) { return w.path !== root.currentWallpaper })
            if (pool.length === 0) pool = list
        }
        var pick = pool[Math.floor(Math.random() * pool.length)]
        if (pick) applyWallpaper(pick)
    }

    function loadWallpapers() {
        root.wallpaperList = []
        root.wallsLoaded = false
        root.thumbsReady = false
        if (!wallpaperListProc.running) wallpaperListProc.running = true
    }

    Process {
        id: thumbDirProc
        command: ["mkdir", "-p", root.cachePath + "/wallpaper-thumbs"]
        onExited: root.loadWallpapers()
    }

    Process {
        id: wallpaperListProc
        command: ["bash", "-c", "find '" + root.wallpaperPath + "' -maxdepth 1 -type f \\( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.gif' -o -iname '*.png' -o -iname '*.webp' \\) ! -name '.*' 2>/dev/null | sort"]
        stdout: SplitParser {
            onRead: data => {
                var path = data.trim()
                if (path.length === 0) return
                var parts = path.split("/")
                var name = parts[parts.length - 1]
                var current = root.wallpaperList.slice()
                current.push({ name: name, path: path })
                root.wallpaperList = current
            }
        }
        onExited: {
            root.wallsLoaded = true
            if (!thumbGenProc.running) thumbGenProc.running = true
        }
    }

    Process {
        id: thumbGenProc
        command: ["bash", "-c",
            "THUMB_DIR='" + root.cachePath + "/wallpaper-thumbs' && " +
            "WALL_DIR='" + root.wallpaperPath + "' && " +
            "cd \"$THUMB_DIR\" && " +
            "find \"$WALL_DIR\" -maxdepth 1 -type f \\( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.gif' -o -iname '*.png' -o -iname '*.webp' \\) ! -name '.*' 2>/dev/null | " +
            "while IFS= read -r f; do " +
            "  hash=$(echo -n \"$f\" | md5sum | cut -d' ' -f1); " +
            "  thumb=\"$THUMB_DIR/${hash}.jpg\"; " +
            "  if [ ! -f \"$thumb\" ] || [ \"$f\" -nt \"$thumb\" ]; then " +
            "    if command -v vipsthumbnail >/dev/null 2>&1; then " +
            "      case \"$f\" in " +
            "        *.gif) convert \"${f}[0]\" -thumbnail 180x120^ -gravity center -extent 180x120 -quality 85 \"$thumb\" 2>/dev/null ;; " +
            "        *) vipsthumbnail \"$f\" -s 180x120 -o \"$thumb\" 2>/dev/null || convert \"$f\" -thumbnail 180x120^ -gravity center -extent 180x120 -quality 85 \"$thumb\" 2>/dev/null ;; " +
            "      esac; " +
            "    else " +
            "      case \"$f\" in " +
            "        *.gif) convert \"${f}[0]\" -thumbnail 180x120^ -gravity center -extent 180x120 -quality 85 \"$thumb\" 2>/dev/null ;; " +
            "        *) convert \"$f\" -thumbnail 180x120^ -gravity center -extent 180x120 -quality 85 \"$thumb\" 2>/dev/null ;; " +
            "      esac; " +
            "    fi; " +
            "  fi; " +
            "done"
        ]
        onExited: {
            root.thumbsReady = true
            if (!hashAllProc.running) hashAllProc.running = true
        }
    }

    Process {
    id: hashAllProc
    command: ["bash", "-c", "for f in '" + root.wallpaperPath + "'/*; do [ -f \"$f\" ] && echo \"$f|$(echo -n \"$f\" | md5sum | cut -d' ' -f1)\"; done"]
    stdout: SplitParser {
        onRead: data => {
            var parts = data.trim().split("|")
            if (parts.length === 2 && parts[0] && parts[1]) {
                var updated = root.wallpaperHashes
                updated[parts[0]] = parts[1]
                root.wallpaperHashes = updated
                root.wallpaperHashesChanged()
            }
        }
    }
}

    Process {
        id: applyWallProc
        onExited: {
            if (!walColorsProc.running) walColorsProc.running = true
        }
    }

    Process {
        id: walColorsProc
        command: ["bash", "-c", "cat '" + root.cachePath + "/wal/colors.json' 2>/dev/null"]
        stdout: SplitParser {
            splitMarker: ""
            onRead: data => {
                try {
                    var json = JSON.parse(data)
                    if (json.special) {
                        root.walBackground = json.special.background || root.walBackground
                        root.walForeground = json.special.foreground || root.walForeground
                    }
                    if (json.colors) {
                        root.walColor1 = json.colors.color1 || root.walColor1
                        root.walColor2 = json.colors.color2 || root.walColor2
                        root.walColor4 = json.colors.color4 || root.walColor4
                        root.walColor5 = json.colors.color5 || root.walColor5
                        root.walColor8 = json.colors.color8 || root.walColor8
                        root.walColor13 = json.colors.color13 || root.walColor13
                    }
                } catch(e) {}
            }
        }
        onExited: {
            if (root.walApplying) {
                if (!walStepKitty.running) walStepKitty.running = true
            }
        }
    }

    Process {
        id: walStepKitty
        command: ["bash", "-c", "pkill -SIGUSR1 kitty 2>/dev/null || true"]
        onExited: {
            if (!walStepBlur.running) walStepBlur.running = true
        }
    }

    Process {
        id: walStepBlur
        command: {
            var wp = root.currentWallpaper
            if (wp.endsWith(".gif"))
                return ["bash", "-c", "convert '" + wp + "[0]' -resize 1920x -blur 0x8 -quality 85 '" + root.wallpaperPath + "/.current-blurred.jpg' 2>/dev/null"]
            else
                return ["bash", "-c", "convert '" + wp + "' -resize 1920x -blur 0x8 -quality 85 '" + root.wallpaperPath + "/.current-blurred.jpg' 2>/dev/null"]
        }
        onExited: root.walApplying = false
    }

    Process {
        id: currentWallProc
        command: ["bash", "-c", "readlink -f '" + root.wallpaperPath + "/current' 2>/dev/null || echo ''"]
        stdout: SplitParser { onRead: data => root.currentWallpaper = data.trim() }
    }

    Process {
        id: loadUsageProc
        command: ["bash", "-c", "cat '" + root.configPath + "/app_usage.json' 2>/dev/null || echo '{}'"]
        stdout: SplitParser {
            splitMarker: ""
            onRead: data => {
                try { root.appUsage = JSON.parse(data.trim()) } catch(e) { root.appUsage = {} }
            }
        }
    }

    Process { id: saveUsageProc }
    Process {
        id: loadFavoritesProc
        command: ["bash", "-c", "cat '" + root.configPath + "/app_favorites.json' 2>/dev/null || echo '{}'"]
        stdout: SplitParser {
            splitMarker: ""
            onRead: data => {
                try { root.appFavorites = JSON.parse(data.trim()) } catch(e) { root.appFavorites = {} }
            }
        }
    }
    Process { id: saveFavoritesProc }
    Process { id: launchProc }

    Process {
        id: appListProc
        command: ["bash", "-c",
            "for f in /usr/share/applications/*.desktop '" + root.homePath + "/.local/share/applications'/*.desktop; do " +
            "  [ -f \"$f\" ] || continue; " +
            "  grep -qi '^NoDisplay=true' \"$f\" && continue; " +
            "  grep -qi '^Hidden=true' \"$f\" && continue; " +
            "  name=$(grep -m1 '^Name=' \"$f\" | cut -d= -f2-); " +
            "  exec=$(grep -m1 '^Exec=' \"$f\" | cut -d= -f2- | sed 's/ %[fFuUdDnNickvm]//g'); " +
            "  icon=$(grep -m1 '^Icon=' \"$f\" | cut -d= -f2-); " +
            "  [ -z \"$name\" ] && continue; " +
            "  [ -z \"$exec\" ] && continue; " +
            "  printf '%s\\t%s\\t%s\\n' \"$name\" \"$exec\" \"$icon\"; " +
            "done | sort -f -t$'\\t' -k1,1 | awk -F'\\t' '!seen[$1]++'"
        ]
        stdout: SplitParser {
            onRead: data => {
                var line = data.trim()
                if (line.length === 0) return
                var parts = line.split("\t")
                if (parts.length < 2) return
                var current = root.appList.slice()
                current.push({ name: parts[0], exec: parts[1], icon: parts.length > 2 ? parts[2] : "" })
                root.appList = current
            }
        }
    }

    Process {
        id: wifiStatusProc
        command: ["bash", "-c", "nmcli radio wifi 2>/dev/null || echo 'disabled'"]
        stdout: SplitParser {
            onRead: data => {
                var enabled = data.trim() === "enabled"
                root.wifiEnabled = enabled
                if (!enabled) {
                    root.wifiCurrentSSID = ""
                    root.wifiSignal = 0
                    root.wifiNetworks = []
                    root.wifiScanning = false
                }
            }
        }
    }

    Process {
        id: wifiCurrentProc
        command: ["bash", "-c", "line=$(nmcli -t -f active,signal,ssid dev wifi 2>/dev/null | grep '^yes:' | head -1); if [ -n \"$line\" ]; then echo \"$line\"; else echo 'no:0:'; fi"]
        stdout: SplitParser {
            onRead: data => {
                var line = data.trim()
                if (line.startsWith("yes:")) {
                    var rest = line.slice(4)
                    var idx = rest.indexOf(":")
                    if (idx !== -1) {
                        root.wifiSignal = parseInt(rest.slice(0, idx)) || 0
                        root.wifiCurrentSSID = rest.slice(idx + 1).replace(/\\:/g, ":")
                        return
                    }
                }
                root.wifiCurrentSSID = ""
                root.wifiSignal = 0
            }
        }
    }

    Process {
        id: wifiSavedProc
        property var buffer: ({})
        onRunningChanged: if (running) buffer = ({})
        command: ["bash", "-c", "nmcli -t -f TYPE,NAME connection show 2>/dev/null | grep '^802-11-wireless:' | while IFS= read -r line; do name=$(printf '%s' \"${line#802-11-wireless:}\" | sed 's/\\\\:/:/g'); ssid=$(nmcli -g 802-11-wireless.ssid connection show \"$name\" 2>/dev/null); [ -n \"$ssid\" ] && printf '%s\\t%s\\n' \"$ssid\" \"$name\"; done"]
        stdout: SplitParser {
            onRead: data => {
                var line = data.trim()
                if (!line) return
                var idx = line.indexOf("\t")
                if (idx <= 0) return
                var ssid = line.slice(0, idx)
                var name = line.slice(idx + 1)
                wifiSavedProc.buffer[ssid] = name
            }
        }
        onExited: root.wifiSavedProfiles = wifiSavedProc.buffer
    }

    Process {
        id: wifiScanProc
        property bool useRescan: true
        command: ["bash", "-c",
            "if [ \"$(nmcli radio wifi 2>/dev/null)\" != \"enabled\" ]; then exit 0; fi; " +
            (useRescan ? "nmcli -t -f ACTIVE,SIGNAL,SECURITY,SSID dev wifi list --rescan yes 2>/dev/null || " : "") +
            "nmcli -t -f ACTIVE,SIGNAL,SECURITY,SSID dev wifi list --rescan no 2>/dev/null"
        ]
        stdout: SplitParser {
            onRead: data => {
                var line = data.trim()
                if (line.length === 0) return
                var parts = line.split(":")
                if (parts.length < 4) return
                var active = parts[0]
                var signal = parseInt(parts[1]) || 0
                var security = parts[2]
                var ssid = parts.slice(3).join(":").replace(/\\:/g, ":")
                if (active === "yes" || ssid === "" || ssid === root.wifiCurrentSSID) return
                var current = root.wifiScannedBuffer
                for (var i = 0; i < current.length; i++) {
                    if (current[i].ssid === ssid) {
                        if (signal > current[i].signal) current[i].signal = signal
                        return
                    }
                }
                current.push({ ssid: ssid, signal: signal, security: security })
            }
        }
        onExited: {
            var sorted = root.wifiScannedBuffer.slice().sort(function(a, b) { return b.signal - a.signal })
            root.wifiNetworks = sorted
            root.wifiScanning = false
        }
    }

    Process {
        id: wifiToggleProc
        command: ["bash", "-c", root.wifiEnabled ? "nmcli radio wifi off" : "rfkill unblock wifi 2>/dev/null; nmcli radio wifi on"]
        onExited: {
            if (!wifiStatusProc.running) wifiStatusProc.running = true
            wifiScanDelayTimer.start()
        }
    }

    Timer {
        id: wifiScanDelayTimer
        interval: 2000
        repeat: false
        onTriggered: {
            if (root.wifiEnabled) refreshWifi(true)
        }
    }

    Process {
        id: wifiConnectProc
        property string ssid: ""
        property string password: ""
        property string savedProfile: ""
        property bool usedSaved: false
        command: {
            if (usedSaved && savedProfile !== "") {
                return ["bash", "-c",
                    "nmcli connection modify \"$1\" connection.autoconnect yes 2>/dev/null; nmcli connection up \"$1\" 2>&1",
                    "_", savedProfile
                ]
            } else if (password !== "") {
                return ["bash", "-c",
                    "if [ -n \"$3\" ]; then nmcli connection delete \"$3\" >/dev/null 2>&1; fi; " +
                    "if nmcli dev wifi connect \"$1\" password \"$2\" 2>&1; then " +
                    "  con=$(nmcli -t -f NAME,TYPE,ACTIVE connection show 2>/dev/null | grep ':802-11-wireless:yes$' | head -1 | sed 's/:802-11-wireless:yes$//; s/\\\\:/:/g'); " +
                    "  [ -n \"$con\" ] && nmcli connection modify \"$con\" connection.autoconnect yes 2>/dev/null; " +
                    "  exit 0; " +
                    "else exit 1; fi",
                    "_", ssid, password, savedProfile
                ]
            } else {
                return ["bash", "-c",
                    "if nmcli dev wifi connect \"$1\" 2>&1; then " +
                    "  con=$(nmcli -t -f NAME,TYPE,ACTIVE connection show 2>/dev/null | grep ':802-11-wireless:yes$' | head -1 | sed 's/:802-11-wireless:yes$//; s/\\\\:/:/g'); " +
                    "  [ -n \"$con\" ] && nmcli connection modify \"$con\" connection.autoconnect yes 2>/dev/null; " +
                    "  exit 0; " +
                    "else exit 1; fi",
                    "_", ssid
                ]
            }
        }
        onExited: function(exitCode) {
            root.wifiConnecting = false
            root.wifiConnectingSSID = ""
            if (exitCode === 0) {
                root.wifiPasswordSSID = ""
                root.wifiError = ""
            } else {
                if (usedSaved) {
                    root.wifiPasswordSSID = ssid
                    root.wifiError = "Saved password failed — enter password"
                } else {
                    root.wifiError = "Failed to connect to " + ssid
                }
            }
            if (!wifiCurrentProc.running) wifiCurrentProc.running = true
            if (!wifiSavedProc.running) wifiSavedProc.running = true
            wifiScanDelayTimer.start()
        }
    }

    Process {
        id: wifiForgetProc
        property string profileName: ""
        command: ["nmcli", "connection", "delete", profileName]
        onExited: {
            if (!wifiSavedProc.running) wifiSavedProc.running = true
            if (!wifiCurrentProc.running) wifiCurrentProc.running = true
            refreshWifi(false)
        }
    }

    Process {
        id: wifiDisconnectProc
        command: ["bash", "-c", "for dev in $(nmcli -t -f device,type dev 2>/dev/null | grep ':wifi$' | cut -d: -f1); do nmcli dev disconnect \"$dev\" 2>/dev/null; done"]
        onExited: {
            root.wifiCurrentSSID = ""
            root.wifiSignal = 0
            refreshWifi(false)
        }
    }

    Process {
        id: btStatusProc
        command: ["bash", "-c", "bluetoothctl show 2>/dev/null | grep -q 'Powered: yes' && echo 'true' || echo 'false'"]
        stdout: SplitParser {
            onRead: data => root.btEnabled = data.trim() === "true"
        }
        onExited: {
            if (root.btEnabled) {
                if (!btDevicesProc.running) btDevicesProc.running = true
            } else {
                root.btPairedDevices = []
                root.btAvailableDevices = []
                root.btScanning = false
            }
        }
    }

    Process {
        id: btToggleOnProc
        command: ["bash", "-c", "rfkill unblock bluetooth 2>/dev/null; bluetoothctl power on 2>/dev/null"]
        onExited: btToggleDelayTimer.start()
    }

    Timer {
        id: btToggleDelayTimer
        interval: 800
        repeat: false
        onTriggered: refreshBluetooth()
    }

    Process {
        id: btToggleOffProc
        command: ["bash", "-c", "bluetoothctl power off 2>/dev/null"]
        onExited: {
            root.btEnabled = false
            root.btPairedDevices = []
            root.btAvailableDevices = []
            root.btScanning = false
        }
    }

    Process {
        id: btDevicesProc
        property var buffer: []
        onRunningChanged: if (running) buffer = []
        command: ["bash", "-c",
            "(bluetoothctl devices Paired 2>/dev/null || bluetoothctl devices 2>/dev/null) | grep '^Device' | while IFS= read -r line; do " +
            "  mac=$(printf '%s' \"$line\" | awk '{print $2}'); " +
            "  name=$(printf '%s' \"$line\" | cut -d' ' -f3-); " +
            "  info=$(bluetoothctl info \"$mac\" 2>/dev/null); " +
            "  paired=$(printf '%s' \"$info\" | grep -oP 'Paired: \\K\\w+'); " +
            "  connected=$(printf '%s' \"$info\" | grep -oP 'Connected: \\K\\w+'); " +
            "  if [ \"$paired\" = \"yes\" ]; then printf '%s|%s|%s\\n' \"$mac\" \"$name\" \"$connected\"; fi; " +
            "done"
        ]
        stdout: SplitParser {
            onRead: data => {
                var line = data.trim()
                if (line.length === 0) return
                var parts = line.split("|")
                if (parts.length < 3) return
                var mac = parts[0]
                var name = parts[1]
                var connected = parts[2] === "yes"
                for (var i = 0; i < btDevicesProc.buffer.length; i++) {
                    if (btDevicesProc.buffer[i].mac === mac) return
                }
                btDevicesProc.buffer.push({ mac: mac, name: name, connected: connected })
            }
        }
        onExited: root.btPairedDevices = btDevicesProc.buffer.slice()
    }

    Process {
        id: btScanProc
        property var buffer: []
        onRunningChanged: if (running) buffer = []
        command: ["bash", "-c",
            "bluetoothctl --timeout 5 scan on >/dev/null 2>&1; " +
            "bluetoothctl devices 2>/dev/null | grep '^Device' | while IFS= read -r line; do " +
            "  mac=$(printf '%s' \"$line\" | awk '{print $2}'); " +
            "  name=$(printf '%s' \"$line\" | cut -d' ' -f3-); " +
            "  info=$(bluetoothctl info \"$mac\" 2>/dev/null); " +
            "  paired=$(printf '%s' \"$info\" | grep -oP 'Paired: \\K\\w+'); " +
            "  if [ \"$paired\" != \"yes\" ] && [ -n \"$name\" ] && [ \"$name\" != \"$mac\" ] && [ \"$name\" != \"${mac//:/-}\" ]; then " +
            "    printf '%s|%s\\n' \"$mac\" \"$name\"; " +
            "  fi; " +
            "done"
        ]
        stdout: SplitParser {
            onRead: data => {
                var line = data.trim()
                if (line.length === 0) return
                var parts = line.split("|")
                if (parts.length < 2) return
                var mac = parts[0]
                var name = parts[1]
                if (mac.length !== 17) return
                for (var j = 0; j < btScanProc.buffer.length; j++) {
                    if (btScanProc.buffer[j].mac === mac) return
                }
                btScanProc.buffer.push({ mac: mac, name: name })
            }
        }
        onExited: {
            root.btAvailableDevices = btScanProc.buffer.slice()
            root.btScanning = false
        }
    }

    Process {
        id: btActionProc
        onExited: {
            root.btConnectingMAC = ""
            btActionDelayTimer.start()
        }
    }

    Timer {
        id: btActionDelayTimer
        interval: 1500
        repeat: false
        onTriggered: refreshBluetooth()
    }

    Bar { id: topBar; screen: root.primaryScreen }
    Dashboard { id: dashboardPanel; screen: root.primaryScreen }
    MusicPanel { id: musicPanelWin; screen: root.primaryScreen }
    WifiPanel { id: wifiPanelWin; screen: root.primaryScreen }
    BluetoothPanel { id: btPanelWin; screen: root.primaryScreen }
    LauncherPanel { id: launcherPanelWin; screen: root.primaryScreen }
    NotificationPanel { id: notifPanelWin; screen: root.primaryScreen }
    CalendarPanel { id: calendarPanelWin; screen: root.primaryScreen }
    NotificationToast { screen: root.primaryScreen }
    OsdOverlay { screen: root.primaryScreen }

    HyprlandFocusGrab {
        id: panelFocusGrab
        active: root.anyPanelVisible && !root.panelGraceActive
        windows: [ topBar, dashboardPanel, musicPanelWin, wifiPanelWin, btPanelWin, launcherPanelWin, notifPanelWin, calendarPanelWin ]
        onCleared: root.closeAllPanels()
    }

    IpcHandler {
        target: "launcher"
        function toggle() {
            root.activeTab = 0
            root.toggleLauncher()
        }
    }
    IpcHandler {
        target: "dashboard"
        function toggle() { root.toggleDashboard() }
    }
    IpcHandler {
        target: "music"
        function toggle() { root.toggleMusic() }
    }
    IpcHandler {
        target: "wallpaper"
        function toggle() {
            if (!root.launcherVisible) {
                root.activeTab = 1
                root.toggleLauncher()
            } else if (root.activeTab === 1) {
                root.toggleLauncher()
            } else {
                root.activeTab = 1
                if (!root.wallsLoaded) root.loadWallpapers()
            }
        }
    }
    IpcHandler {
        target: "randomwallpaper"
        function apply(path: string) {
            root.applyWallpaper({ path: path, name: path.split("/").pop() })
        }
    }
    IpcHandler {
        target: "wifi"
        function toggle() { root.toggleWifi() }
    }
    IpcHandler {
        target: "bluetooth"
        function toggle() { root.toggleBluetooth() }
    }
    IpcHandler {
        target: "notifications"
        function toggle() { root.toggleNotifications() }
    }
    IpcHandler {
        target: "calendar"
        function toggle() { root.toggleCalendar() }
    }
    IpcHandler {
        target: "osd"
        function showVolume() { root.showVolumeOsd() }
        function showBrightness() { root.showBrightnessOsd() }
    }
}

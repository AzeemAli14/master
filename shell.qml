import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ShellRoot {

    id: root

    ListModel {
        id: notifModel
    }

    property string historyOutput: ""
    property int activeCount: notifModel.count
    property bool initialLoadDone: false
    property var dismissedIds: ({})

    function formatTime(timestamp) {
        if (!timestamp || timestamp === 0) return "Earlier";
        const diff = Math.floor((Date.now() - timestamp) / 1000);
        if (diff < 10) return "now";
        if (diff < 60) return diff + "s ago";
        if (diff < 3600) return Math.floor(diff / 60) + "m ago";
        if (diff < 86400) return Math.floor(diff / 3600) + "h ago";
        return Math.floor(diff / 86400) + "d ago";
    }

    function getIcon(appName, iconName, summary, body) {
        const a = (appName || "").toLowerCase();
        const i = (iconName || "").toLowerCase();
        const s = (summary || "").toLowerCase();
        const b = (body || "").toLowerCase();
        const combined = a + "|" + i + "|" + s + "|" + b;
        
        if (combined.indexOf("snapchat") !== -1) {
            console.log("[ICON_DEBUG] Snapchat Match! App:", a, "Summary:", s);
        }

        if (/snapchat/i.test(combined)) return "";
        if (/facebook/i.test(combined)) return "";
        if (/whatsapp/i.test(combined)) return "󰖣";
        if (/firefox/i.test(combined))  return "󰈹";
        if (/discord/i.test(combined))  return "󰙯";
        if (/spotify/i.test(combined))  return "󰓇";
        if (/telegram/i.test(combined)) return "󰔁";
        if (/slack/i.test(combined))    return "󰒱";
        if (/reddit/i.test(combined))   return "";
        if (/instagram/i.test(combined)) return "";
        if (/github/i.test(combined))   return "";
        if (/google/i.test(combined))   return "";
        if (/slack/i.test(combined))    return "󰒱";
        if (/messages/i.test(combined)) return "󰵅";
        if (/(terminal|foot|kitty)/i.test(combined)) return "󰆍";
        if (/(mail|outlook|thunderbird)/i.test(combined)) return "󰇰";
        if (/calendar/i.test(combined)) return "󰃭";
        
        return "󰂚"; 
    }

    Timer {
        interval: 30000
        running: true
        repeat: true
        onTriggered: {
            for (let i = 0; i < notifModel.count; i++) {
                const item = notifModel.get(i);
                if (item.timestamp > 0) {
                    notifModel.setProperty(i, "time", formatTime(item.timestamp));
                }
            }
        }
    }

    QtObject {
        id: theme
        property color accent: "#cba6f7"
        property color background: "#11111b"
        property color foreground: "#cdd6f4"
        property color subtext: "#bac2de"
        property color surface: "#1e1e2e"
        property color border: "#a3850e"

        function load() {
            themeLoader.running = false
            themeLoader.running = true
        }
    }

    FileView {
        path: "/home/azeem/.config/omarchy/current/theme/colors.toml"
        watchChanges: true
        onFileChanged: theme.load()
    }

    Process {
        id: themeLoader
        command: [
            "python3",
            "-c",
            "import tomllib, json, os; p = os.path.expanduser('~/.config/omarchy/current/theme/colors.toml'); print(json.dumps(tomllib.load(open(p, 'rb'))))"
        ]
        stdout: SplitParser {
            onRead: data => {
                try {
                    const colors = JSON.parse(data)
                    theme.accent = colors.accent || "#cba6f7"
                    theme.background = colors.background || "#11111b"
                    theme.foreground = colors.foreground || "#cdd6f4"
                    theme.subtext = colors.color7 || "#bac2de"
                    theme.surface = colors.color8 || "#1e1e2e"
                    theme.border = colors.color2 || colors.accent || "#a3850e"
                } catch (e) {
                    console.error("Failed to parse theme colors:", e)
                }
            }
        }
    }

    function refreshNotifications() {
        if (makoHistory.running) return;
        historyOutput = ""
        makoHistory.running = true
    }

    Component.onCompleted: {
        theme.load()
        refreshNotifications()
    }

    // REALTIME NOTIFICATION WATCHER
    Process {
        id: notificationWatcher

        command: [
            "sh",
            "-c",
            "dbus-monitor \"interface='org.freedesktop.Notifications',member='Notify'\""
        ]

        running: true

        stdout: SplitParser {
            onRead: data => {
                refreshNotifications()
            }
        }
    }

    // MAKO HISTORY
    Process {
        id: makoHistory

        command: ["makoctl", "history", "-j"]

        stdout: SplitParser {
            onRead: data => {
                historyOutput += data
            }
        }

        onRunningChanged: {
            if (!running) {
                if (historyOutput.length > 0) {
                    try {
                        const list = JSON.parse(historyOutput)
                        const historyIds = {}
                        let modelIds = {}

                        // Map history IDs
                        for (let i = 0; i < list.length; i++) {
                            historyIds[list[i].id] = list[i]
                        }

                        // Map current model IDs
                        for (let i = 0; i < notifModel.count; i++) {
                            const makoId = notifModel.get(i).makoId
                            modelIds[makoId] = i
                        }

                        // Remove notifications no longer in history
                        for (let i = notifModel.count - 1; i >= 0; i--) {
                            const makoId = notifModel.get(i).makoId
                            if (!historyIds[makoId]) {
                                notifModel.remove(i)
                            }
                        }

                        // Update existing IDs after removal
                        modelIds = {}
                        for (let i = 0; i < notifModel.count; i++) {
                            modelIds[notifModel.get(i).makoId] = i
                        }

                        // Add new notifications from history (iterate backwards to maintain order)
                        for (let i = list.length - 1; i >= 0; i--) {
                            const item = list[i]
                            if (dismissedIds[item.id]) continue;
                            
                            if (modelIds[item.id] === undefined) {
                                const ts = initialLoadDone ? Date.now() : 0
                                notifModel.insert(0, {
                                    "makoId": item.id,
                                    "summary": item.summary || "",
                                    "body": item.body || "",
                                    "appName": item.app_name || "",
                                    "appIcon": item.app_icon || "",
                                    "timestamp": ts,
                                    "time": formatTime(ts)
                                })
                            }
                        }

                        while (notifModel.count > 100) {
                            notifModel.remove(notifModel.count - 1)
                        }

                    } catch (e) {
                        console.error("Failed to parse Mako history:", e)
                    }
                }
                initialLoadDone = true
            }
        }
    }

    Process {
        id: makoInvoke
        function invoke(id) {
            command = ["makoctl", "invoke", "-i", id]
            running = true
        }
    }

    Process {
        id: makoDismissAll
        command: ["makoctl", "dismiss", "-a"]
    }

    IpcHandler {
        target: "menuIpc"

        property int count: activeCount

        function toggle() {
            menuWindow.visible = !menuWindow.visible
        }
    }

    PanelWindow {

        id: menuWindow

        anchors {
            top: true
            left: true
            right: true
            bottom: true
        }

        visible: false

        color: "transparent"

        WlrLayershell.layer: WlrLayershell.Overlay
        WlrLayershell.namespace: "notifications-menu"

        MouseArea {
            anchors.fill: parent
            onClicked: menuWindow.visible = false
        }

        // MAIN GLASS CARD
        Rectangle {

            id: mainCard

            width: 420
            height: 800

            anchors.centerIn: parent

            radius: 15

            color: Qt.rgba(theme.background.r, theme.background.g, theme.background.b, 0.65)

            border.width: 2
            border.color: theme.border

            layer.enabled: true
            layer.smooth: true

            scale: menuWindow.visible ? 1.0 : 0.92
            opacity: menuWindow.visible ? 1 : 0

            Behavior on opacity {
                NumberAnimation {
                    duration: 180
                    easing.type: Easing.OutCubic
                }
            }

            Behavior on scale {
                NumberAnimation {
                    duration: 220
                    easing.type: Easing.OutBack
                }
            }

            Rectangle {
                anchors.fill: parent
                radius: parent.radius

                gradient: Gradient {

                    GradientStop {
                        position: 0.0
                        color: Qt.rgba(1, 1, 1, 0.10)
                    }

                    GradientStop {
                        position: 1.0
                        color: Qt.rgba(1, 1, 1, 0.03)
                    }
                }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: (mouse) => mouse.accepted = true
            }

            ColumnLayout {

                anchors.fill: parent
                anchors.margins: 26

                spacing: 20

                // HEADER
                RowLayout {

                    Layout.fillWidth: true

                    Rectangle {
                        width: 48
                        height: 48

                        radius: 16

                        color: Qt.rgba(theme.accent.r, theme.accent.g, theme.accent.b, 0.12)

                        Text {
                            anchors.centerIn: parent

                            text: "󰂚"

                            color: theme.accent

                            font.pixelSize: 24
                        }
                    }

                    ColumnLayout {

                        spacing: 2

                        Text {
                            text: "Notifications"

                            color: theme.foreground

                            font.pixelSize: 26
                            font.bold: true
                        }

                        Text {
                            text: notifModel.count + " messages"

                            color: theme.subtext

                            font.pixelSize: 13
                        }
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    Rectangle {

                        width: 38
                        height: 38

                        radius: 14

                        color: closeMouse.containsMouse
                               ? Qt.rgba(1,1,1,0.12)
                               : "transparent"

                        border.width: 1
                        border.color: Qt.rgba(1,1,1,0.08)

                        Behavior on color {
                            ColorAnimation {
                                duration: 120
                            }
                        }

                        Text {
                            anchors.centerIn: parent

                            text: "󰅖"

                            color: theme.subtext

                            font.pixelSize: 18
                        }


                        MouseArea {

                            id: closeMouse

                            anchors.fill: parent

                            hoverEnabled: true

                            cursorShape: Qt.PointingHandCursor

                            onClicked: menuWindow.visible = false
                        }
                    }
                }

                // NOTIFICATION LIST
                ListView {

                    id: listView

                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    spacing: 14

                    clip: true

                    model: notifModel

                    delegate: Rectangle {

                        width: listView.width

                        height: bodyText.paintedHeight + 76

                        radius: 22

                        color: notifMouse.containsMouse
                               ? Qt.rgba(theme.surface.r, theme.surface.g, theme.surface.b, 0.6)
                               : Qt.rgba(theme.surface.r, theme.surface.g, theme.surface.b, 0.4)

                        border.width: 1
                        border.color: Qt.rgba(1, 1, 1, 0.07)

                        Behavior on color {
                            ColorAnimation {
                                duration: 120
                            }
                        }

                        scale: notifMouse.containsMouse ? 1.02 : 1.0

                        Behavior on scale {
                            NumberAnimation {
                                duration: 120
                            }
                        }

                        RowLayout {

                            anchors.fill: parent
                            anchors.margins: 18

                            spacing: 16

                            // ICON
                            Rectangle {

                                width: 54
                                height: 54

                                radius: 10

                                color: Qt.rgba(theme.accent.r, theme.accent.g, theme.accent.b, 0.12)

                                Text {
                                    anchors.centerIn: parent

                                    text: getIcon(appName, appIcon, summary, body)

                                    color: theme.accent

                                    font.pixelSize: 28
                                }
                            }

                            // CONTENT
                            ColumnLayout {

                                Layout.fillWidth: true

                                spacing: 6

                                RowLayout {

                                    Layout.fillWidth: true

                                    Text {

                                        text: summary

                                        color: theme.foreground

                                        font.bold: true
                                        font.pixelSize: 16

                                        Layout.fillWidth: true

                                        elide: Text.ElideRight
                                    }

                                    Text {

                                        text: time

                                        color: theme.subtext

                                        font.pixelSize: 12
                                    }
                                }

                                Text {

                                    id: bodyText

                                    text: body

                                    Layout.fillWidth: true

                                    color: theme.subtext

                                    font.pixelSize: 14

                                    wrapMode: Text.WordWrap

                                    maximumLineCount: 3

                                    elide: Text.ElideRight
                                }

                                Text {

                                    text: appName

                                    color: theme.subtext

                                    font.pixelSize: 12
                                }
                            }
                        }

                        MouseArea {

                            id: notifMouse

                            anchors.fill: parent

                            hoverEnabled: true

                            cursorShape: Qt.PointingHandCursor

                            onClicked: {
                                makoInvoke.invoke(makoId)
                                let d = Object.assign({}, dismissedIds);
                                d[makoId] = true;
                                dismissedIds = d;
                                notifModel.remove(index)
                            }
                        }
                    }

                    ScrollBar.vertical: ScrollBar {

                        policy: listView.contentHeight > listView.height
                                ? ScrollBar.AlwaysOn
                                : ScrollBar.AlwaysOff

                        width: 6

                        contentItem: Rectangle {
                            implicitWidth: 6
                            radius: 999

                            color: Qt.rgba(1,1,1,0.18)
                        }

                        background: Item {}
                    }

                    // EMPTY STATE
                    Text {

                        anchors.centerIn: parent

                        visible: notifModel.count === 0

                        text: "󰂜\n\nNo notifications"

                        horizontalAlignment: Text.AlignHCenter

                        color: theme.subtext

                        font.pixelSize: 18
                    }
                }

                // FOOTER
                Rectangle {

                    Layout.alignment: Qt.AlignRight

                    width: 150
                    height: 46

                    radius: 18

                    visible: notifModel.count > 0

                    color: dismissMouse.containsMouse
                           ? theme.accent
                           : Qt.rgba(1, 1, 1, 0.08)

                    border.width: 1
                    border.color: Qt.rgba(1, 1, 1, 0.08)

                    Behavior on color {
                        ColorAnimation {
                            duration: 120
                        }
                    }

                    Text {

                        anchors.centerIn: parent

                        text: "Dismiss All"

                        color: dismissMouse.containsMouse
                               ? theme.background
                               : theme.foreground

                        font.bold: true
                        font.pixelSize: 14
                    }

                    MouseArea {

                        id: dismissMouse

                        anchors.fill: parent

                        hoverEnabled: true

                        cursorShape: Qt.PointingHandCursor

                        onClicked: {
                            let d = Object.assign({}, dismissedIds);
                            for (let i = 0; i < notifModel.count; i++) {
                                d[notifModel.get(i).makoId] = true;
                            }
                            dismissedIds = d;
                            makoDismissAll.running = true
                            notifModel.clear()
                        }
                    }
                }
            }
        }
    }
}
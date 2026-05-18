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

    QtObject {
        id: theme
        property color accent: "#cba6f7"
        property color background: "#11111b"
        property color foreground: "#cdd6f4"
        property color subtext: "#bac2de"
        property color surface: "#1e1e2e"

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
            if (!running && historyOutput.length > 0) {

                try {

                    const list = JSON.parse(historyOutput)

                    const existingIds = {}

                    for (let i = 0; i < notifModel.count; i++) {
                        existingIds[notifModel.get(i).makoId] = true
                    }

                    for (const item of list) {

                        if (!existingIds[item.id]) {

                            notifModel.insert(0, {
                                "makoId": item.id,
                                "summary": item.summary || "",
                                "body": item.body || "",
                                "appName": item.app_name || "",
                                "time": "now"
                            })
                        }
                    }

                    while (notifModel.count > 50) {
                        notifModel.remove(notifModel.count - 1)
                    }

                } catch (e) {
                    console.error("Failed to parse Mako history:", e)
                }
            }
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
            height: 560

            anchors.centerIn: parent

            radius: 15

            color: Qt.rgba(theme.background.r, theme.background.g, theme.background.b, 0.8)

            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.08)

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

                                    text: "󰂚"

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
                            makoDismissAll.running = true
                            notifModel.clear()
                        }
                    }
                }
            }
        }
    }
}
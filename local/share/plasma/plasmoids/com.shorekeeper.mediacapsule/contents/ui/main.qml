import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PC3
import org.kde.plasma.private.mpris as Mpris
import org.kde.plasma.plasma5support as P5Support
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root
    preferredRepresentation: fullRepresentation
    Plasmoid.backgroundHints: "NoBackground"

    Mpris.Mpris2Model { id: mprisModel }
    NotificationOverlay { id: notifOverlay }
    readonly property var player: mprisModel.currentPlayer
    readonly property bool hasPlayer: player && player.playbackStatus !== Mpris.PlaybackStatus.Stopped
    readonly property string track: hasPlayer
        ? ((player.artist ? player.artist + " - " : "") + (player.track || "Unknown"))
        : "No Media / Shorekeeper"
    property date now: new Date()
    property bool dnd: false

    Timer { interval: 1000; running: true; repeat: true; triggeredOnStart: true; onTriggered: root.now = new Date() }

    P5Support.DataSource {
        id: exec
        engine: "executable"
        connectedSources: []
        onNewData: function(source, data) { disconnectSource(source); }
        function run(cmd) { connectSource(cmd); }
    }

    function toggleDnd() {
        dnd = !dnd;
        exec.run("qdbus6 org.kde.kded6 /modules/donotdisturb org.kde.kded6.donotdisturb.setEnabled " + (dnd ? "true" : "false"));
    }

    fullRepresentation: Item {
        implicitHeight: Math.max(22, row.implicitHeight)
        implicitWidth: row.implicitWidth + 4
        Layout.preferredWidth: implicitWidth
        Layout.preferredHeight: implicitHeight

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.NoButton
            onWheel: function(wheel) {
                exec.run("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%" + (wheel.angleDelta.y > 0 ? "+" : "-"));
            }
        }

        RowLayout {
            id: row
            anchors.centerIn: parent
            spacing: 8

            Item {
                Layout.alignment: Qt.AlignVCenter
                implicitWidth: bellRow.implicitWidth
                implicitHeight: 16
                Row {
                    id: bellRow
                    anchors.centerIn: parent
                    spacing: 4
                    Kirigami.Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 14
                        height: 14
                        source: "notifications"
                        color: root.dnd ? "#B9B9EF" : "#F2F7FF"
                    }
                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: !root.dnd
                        width: 5
                        height: 5
                        radius: 2.5
                        color: "#75D8F5"
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                    cursorShape: Qt.PointingHandCursor
                    onClicked: function(mouse) {
                        if (mouse.button === Qt.MiddleButton) root.toggleDnd();
                        else exec.run("qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.toggleDashboard");
                    }
                }
            }

            Rectangle {
                Layout.alignment: Qt.AlignVCenter
                Layout.leftMargin: 2
                Layout.rightMargin: 2
                width: 1
                height: 14
                color: Qt.rgba(185/255, 229/255, 250/255, 0.30)
            }

            Text {
                Layout.alignment: Qt.AlignVCenter
                text: Qt.formatTime(root.now, "HH:mm")
                color: "#F2F7FF"
                font.pixelSize: 12
                font.family: "Inter"
                font.weight: Font.Medium
                style: Text.Raised
                styleColor: Qt.rgba(4/255, 8/255, 18/255, 0.85)
            }

            Rectangle {
                Layout.alignment: Qt.AlignVCenter
                Layout.leftMargin: 2
                Layout.rightMargin: 2
                width: 1
                height: 14
                color: Qt.rgba(185/255, 229/255, 250/255, 0.30)
            }

            Text {
                Layout.alignment: Qt.AlignVCenter
                text: "♪"
                color: "#B9E5FA"
                font.pixelSize: 12
                style: Text.Raised
                styleColor: Qt.rgba(4/255, 8/255, 18/255, 0.85)
            }

            Text {
                Layout.alignment: Qt.AlignVCenter
                text: root.track
                color: root.hasPlayer ? "#F2F7FF" : "#B9E5FA"
                font.pixelSize: 11
                font.family: "Inter"
                font.weight: Font.Medium
                elide: Text.ElideRight
                Layout.maximumWidth: 200
                style: Text.Raised
                styleColor: Qt.rgba(4/255, 8/255, 18/255, 0.85)
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: { if (root.player && root.player.canRaise) root.player.Raise(); }
                }
            }

            Row {
                Layout.alignment: Qt.AlignVCenter
                spacing: 2
                PC3.ToolButton {
                    implicitWidth: 20; implicitHeight: 20; padding: 0
                    contentItem: Text { text: "|<"; color: "#B9E5FA"; font.pixelSize: 10; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                    onClicked: if (root.player) root.player.Previous()
                    enabled: root.hasPlayer
                    opacity: enabled ? 1 : 0.45
                }
                PC3.ToolButton {
                    implicitWidth: 20; implicitHeight: 20; padding: 0
                    contentItem: Text {
                        text: root.player && root.player.playbackStatus === Mpris.PlaybackStatus.Playing ? "||" : "▶"
                        color: "#F2F7FF"; font.pixelSize: 10; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
                    }
                    onClicked: if (root.player) root.player.PlayPause()
                    enabled: root.hasPlayer
                    opacity: enabled ? 1 : 0.45
                }
                PC3.ToolButton {
                    implicitWidth: 20; implicitHeight: 20; padding: 0
                    contentItem: Text { text: ">|"; color: "#B9E5FA"; font.pixelSize: 10; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                    onClicked: if (root.player) root.player.Next()
                    enabled: root.hasPlayer
                    opacity: enabled ? 1 : 0.45
                }
            }
        }
    }
}

import QtQuick
import QtQuick.Layouts
import QtQuick.Window
import org.kde.notificationmanager as NotificationManager
import org.kde.kirigami as Kirigami
import org.kde.layershell as LayerShell

Item {
    id: notifRoot
    width: 0
    height: 0
    visible: false

    NotificationManager.Settings {
        id: notifSettings
    }

    NotificationManager.Notifications {
        id: notifModel
        showExpired: false
        showDismissed: false
        showNotifications: true
        showJobs: true
        sortMode: NotificationManager.Notifications.SortByDate
        sortOrder: Qt.DescendingOrder
        groupMode: NotificationManager.Notifications.GroupDisabled
        limit: 4
        urgencies: NotificationManager.Notifications.NormalUrgency | NotificationManager.Notifications.CriticalUrgency
            | (notifSettings.lowPriorityPopups ? NotificationManager.Notifications.LowUrgency : 0)
    }

    Window {
        id: popupWindow
        width: 275
        height: Math.max(48, popupCol.implicitHeight)
        color: "transparent"
        flags: Qt.FramelessWindowHint
        visible: !NotificationManager.Server.inhibited && notifModel.count > 0

        LayerShell.Window.anchors: LayerShell.Window.AnchorTop | LayerShell.Window.AnchorRight
        LayerShell.Window.layer: LayerShell.Window.LayerOverlay
        LayerShell.Window.exclusionZone: -1
        LayerShell.Window.keyboardInteractivity: LayerShell.Window.KeyboardInteractivityNone
        LayerShell.Window.activateOnShow: false
        LayerShell.Window.scope: "notification"
        LayerShell.Window.margins.top: 50
        LayerShell.Window.margins.right: 8

        Column {
            id: popupCol
            width: 275
            spacing: 6

            Repeater {
                id: popupList
                model: notifModel

                delegate: Rectangle {
                    id: pill
                    required property int index
                    required property string summary
                    required property string body
                    required property string iconName
                    required property string applicationName
                    required property string applicationIconName
                    required property var image
                    required property int timeout
                    required property bool resident
                    required property bool hasDefaultAction
                    required property var actionNames
                    required property var actionLabels

                    readonly property var safeActions: actionNames ? actionNames : []
                    readonly property var safeLabels: actionLabels ? actionLabels : []
                    readonly property int effectiveTimeout: (timeout > 0)
                        ? timeout
                        : (notifSettings.popupTimeout > 0 ? notifSettings.popupTimeout : 2500)

                    width: 275
                    implicitHeight: pillContent.implicitHeight + 16
                    height: implicitHeight
                    radius: 18
                    color: pillHover.containsMouse
                        ? Qt.rgba(12/255, 22/255, 44/255, 0.42)
                        : Qt.rgba(8/255, 15/255, 32/255, 0.32)
                    border.color: Qt.rgba(185/255, 229/255, 250/255, 0.34)
                    border.width: 1
                    Behavior on color { ColorAnimation { duration: 150 } }

                    Timer {
                        id: expireTimer
                        interval: pill.effectiveTimeout
                        running: popupWindow.visible && !pillHover.containsMouse && !pill.resident
                        repeat: false
                        onTriggered: notifModel.expire(notifModel.index(pill.index, 0))
                    }

                    MouseArea {
                        id: pillHover
                        anchors.fill: parent
                        hoverEnabled: true
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        cursorShape: Qt.PointingHandCursor
                        onClicked: function(mouse) {
                            var idx = notifModel.index(pill.index, 0);
                            if (mouse.button === Qt.RightButton) {
                                notifModel.close(idx);
                            } else if (pill.hasDefaultAction) {
                                notifModel.invokeDefaultAction(idx, NotificationManager.Notifications.Close);
                            } else {
                                notifModel.expire(idx);
                            }
                        }
                    }

                    ColumnLayout {
                        id: pillContent
                        anchors {
                            left: parent.left
                            right: parent.right
                            top: parent.top
                            leftMargin: 12
                            rightMargin: 12
                            topMargin: 8
                        }
                        spacing: 6

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 10

                            Rectangle {
                                Layout.preferredWidth: 24
                                Layout.preferredHeight: 24
                                Layout.alignment: Qt.AlignVCenter
                                radius: 12
                                color: Qt.rgba(185/255, 229/255, 250/255, 0.14)
                                border.color: Qt.rgba(117/255, 216/255, 245/255, 0.45)
                                border.width: 1
                                clip: true

                                Kirigami.Icon {
                                    anchors.fill: parent
                                    source: pill.image || pill.iconName || pill.applicationIconName || "notifications"
                                    color: "#F2F7FF"
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 1

                                Text {
                                    Layout.fillWidth: true
                                    text: pill.summary || pill.applicationName || "Notification"
                                    color: "#F2F7FF"
                                    font.pixelSize: 12
                                    font.family: "Inter"
                                    font.weight: Font.Bold
                                    elide: Text.ElideRight
                                    maximumLineCount: 1
                                    style: Text.Raised
                                    styleColor: Qt.rgba(4/255, 8/255, 18/255, 0.85)
                                }

                                Text {
                                    Layout.fillWidth: true
                                    visible: text.length > 0
                                    text: (pill.body || "").replace(/<[^>]*>/g, " ").replace(/\s+/g, " ").trim()
                                    color: "#B7C9DB"
                                    font.pixelSize: 11
                                    font.family: "Inter"
                                    wrapMode: Text.Wrap
                                    elide: Text.ElideRight
                                    maximumLineCount: 2
                                    style: Text.Raised
                                    styleColor: Qt.rgba(4/255, 8/255, 18/255, 0.85)
                                }
                            }
                        }

                        Flow {
                            Layout.fillWidth: true
                            visible: pill.safeActions.length > 0
                            spacing: 6

                            Repeater {
                                model: pill.safeActions.length
                                delegate: Rectangle {
                                    required property int index
                                    readonly property string actId: pill.safeActions[index] || ""
                                    readonly property string actLabel: (pill.safeLabels.length > index && pill.safeLabels[index]) ? pill.safeLabels[index] : actId
                                    height: 20
                                    width: chipText.implicitWidth + 14
                                    radius: 10
                                    color: chipMa.containsMouse
                                        ? Qt.rgba(117/255, 216/255, 245/255, 0.28)
                                        : Qt.rgba(185/255, 229/255, 250/255, 0.14)
                                    border.color: Qt.rgba(185/255, 229/255, 250/255, 0.30)
                                    border.width: 1

                                    Text {
                                        id: chipText
                                        anchors.centerIn: parent
                                        text: actLabel
                                        color: "#F2F7FF"
                                        font.pixelSize: 10
                                        font.family: "Inter"
                                        font.weight: Font.Medium
                                    }

                                    MouseArea {
                                        id: chipMa
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: notifModel.invokeAction(notifModel.index(pill.index, 0), actId)
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

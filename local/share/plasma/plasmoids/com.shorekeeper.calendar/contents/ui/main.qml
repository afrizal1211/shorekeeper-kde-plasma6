import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid

PlasmoidItem {
    id: root
    preferredRepresentation: fullRepresentation
    Plasmoid.backgroundHints: "NoBackground"

    property date today: new Date()
    property int viewMonth: today.getMonth()
    property int viewYear: today.getFullYear()
    function daysInMonth(y, m) { return new Date(y, m + 1, 0).getDate(); }
    function firstDow(y, m) { return new Date(y, m, 1).getDay(); }
    function monthName(m) {
        return ["JANUARY","FEBRUARY","MARCH","APRIL","MAY","JUNE","JULY","AUGUST","SEPTEMBER","OCTOBER","NOVEMBER","DECEMBER"][m];
    }

    Timer { interval: 60000; running: true; repeat: true; onTriggered: root.today = new Date() }

    fullRepresentation: Item {
        implicitWidth: 216
        implicitHeight: 216
        Layout.minimumWidth: 216
        Layout.minimumHeight: 216
        Layout.preferredWidth: 216
        Layout.preferredHeight: 216
        Layout.maximumWidth: 216
        Layout.maximumHeight: 216

        Rectangle {
            id: cardBg
            anchors.fill: parent
            radius: 22
            color: cardHover.containsMouse
                ? Qt.rgba(12/255, 22/255, 44/255, 0.34)
                : Qt.rgba(8/255, 15/255, 32/255, 0.28)
            border.color: Qt.rgba(185/255, 229/255, 250/255, 0.32)
            border.width: 1
            Behavior on color { ColorAnimation { duration: 180; easing.type: Easing.OutCubic } }
        }

        MouseArea {
            id: cardHover
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.NoButton
        }

        Item {
            anchors.fill: parent
            anchors.topMargin: 16
            anchors.bottomMargin: 16
            anchors.leftMargin: 16
            anchors.rightMargin: 16

            ColumnLayout {
                id: calCol
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8

                Text {
                    Layout.fillWidth: true
                    Layout.leftMargin: 4
                    text: monthName(root.viewMonth) + " " + root.viewYear
                    color: "#F2F7FF"
                    font.pixelSize: 14
                    font.family: "Inter"
                    font.weight: Font.DemiBold
                    font.letterSpacing: 1.1
                    style: Text.Raised
                    styleColor: Qt.rgba(4/255, 8/255, 18/255, 0.85)
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.viewMonth = root.today.getMonth();
                            root.viewYear = root.today.getFullYear();
                        }
                    }
                }

                Row {
                    Layout.fillWidth: true
                    Repeater {
                        model: ["S","M","T","W","T","F","S"]
                        delegate: Text {
                            width: calCol.width / 7
                            horizontalAlignment: Text.AlignHCenter
                            text: modelData
                            color: "#F2F7FF"
                            opacity: 0.78
                            font.pixelSize: 10
                            font.family: "Inter"
                            font.weight: Font.Medium
                            style: Text.Raised
                            styleColor: Qt.rgba(4/255, 8/255, 18/255, 0.85)
                        }
                    }
                }

                Grid {
                    id: grid
                    Layout.fillWidth: true
                    columns: 7
                    property int dim: daysInMonth(root.viewYear, root.viewMonth)
                    property int fd: firstDow(root.viewYear, root.viewMonth)
                    property int numRows: Math.ceil((fd + dim) / 7)
                    rowSpacing: numRows <= 5 ? 5 : 2

                    Repeater {
                        model: grid.numRows * 7
                        delegate: Item {
                            width: grid.width / 7
                            height: grid.numRows <= 5 ? 23 : 20
                            property int dayNum: index - grid.fd + 1
                            property bool inMonth: dayNum >= 1 && dayNum <= grid.dim
                            property bool isToday: inMonth && dayNum === root.today.getDate() && root.viewMonth === root.today.getMonth() && root.viewYear === root.today.getFullYear()

                            Rectangle {
                                visible: isToday
                                anchors.centerIn: parent
                                width: 25
                                height: 25
                                radius: 12.5
                                color: Qt.rgba(117/255, 216/255, 245/255, 0.24)
                            }

                            Rectangle {
                                anchors.centerIn: parent
                                width: 21
                                height: 21
                                radius: 10.5
                                color: isToday
                                    ? "#75D8F5"
                                    : (ma.containsMouse && inMonth ? Qt.rgba(185/255, 229/255, 250/255, 0.16) : "transparent")
                                Behavior on color { ColorAnimation { duration: 150 } }
                            }

                            Text {
                                anchors.centerIn: parent
                                text: inMonth ? dayNum : ""
                                color: isToday ? "#080F20" : (inMonth ? "#F2F7FF" : "transparent")
                                font.pixelSize: 11
                                font.family: "Inter"
                                font.weight: isToday ? Font.Bold : Font.Normal
                                style: isToday ? Text.Normal : Text.Raised
                                styleColor: Qt.rgba(4/255, 8/255, 18/255, 0.85)
                            }

                            MouseArea {
                                id: ma
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: inMonth ? Qt.PointingHandCursor : Qt.ArrowCursor
                            }
                        }
                    }
                }
            }
        }
    }
}

import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid

PlasmoidItem {
    id: root
    preferredRepresentation: fullRepresentation
    Plasmoid.backgroundHints: "NoBackground"

    property date now: new Date()
    Timer { interval: 1000; running: true; repeat: true; triggeredOnStart: true; onTriggered: root.now = new Date() }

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

        Canvas {
            id: tickRing
            anchors.fill: parent
            anchors.margins: 4
            onPaint: {
                var ctx = getContext("2d");
                ctx.reset();
                var w = width, h = height;
                var inset = 2;
                var x0 = inset, y0 = inset, x1 = w - inset, y1 = h - inset;
                var rr = 16;

                function pointOnRoundedRect(t) {
                    var sW = (x1 - x0) - 2 * rr;
                    var sH = (y1 - y0) - 2 * rr;
                    var aL = Math.PI * rr / 2;
                    var per = 2 * sW + 2 * sH + 4 * aL;
                    var d = ((t % 1) + 1) % 1 * per;
                    if (d < sW) return { x: x0 + rr + d, y: y0, nx: 0, ny: -1 };
                    d -= sW;
                    if (d < aL) { var a = -Math.PI / 2 + d / aL * Math.PI / 2; return { x: x1 - rr + Math.cos(a) * rr, y: y0 + rr + Math.sin(a) * rr, nx: Math.cos(a), ny: Math.sin(a) }; }
                    d -= aL;
                    if (d < sH) return { x: x1, y: y0 + rr + d, nx: 1, ny: 0 };
                    d -= sH;
                    if (d < aL) { var a2 = d / aL * Math.PI / 2; return { x: x1 - rr + Math.cos(a2) * rr, y: y1 - rr + Math.sin(a2) * rr, nx: Math.cos(a2), ny: Math.sin(a2) }; }
                    d -= aL;
                    if (d < sW) return { x: x1 - rr - d, y: y1, nx: 0, ny: 1 };
                    d -= sW;
                    if (d < aL) { var a3 = Math.PI / 2 + d / aL * Math.PI / 2; return { x: x0 + rr + Math.cos(a3) * rr, y: y1 - rr + Math.sin(a3) * rr, nx: Math.cos(a3), ny: Math.sin(a3) }; }
                    d -= aL;
                    if (d < sH) return { x: x0, y: y1 - rr - d, nx: -1, ny: 0 };
                    d -= sH;
                    var a4 = Math.PI + d / aL * Math.PI / 2;
                    return { x: x0 + rr + Math.cos(a4) * rr, y: y0 + rr + Math.sin(a4) * rr, nx: Math.cos(a4), ny: Math.sin(a4) };
                }

                for (var i = 0; i < 60; i++) {
                    var p = pointOnRoundedRect(i / 60);
                    var major = (i % 5 === 0);
                    var len = major ? 8 : 4.5;
                    ctx.strokeStyle = Qt.rgba(185/255, 229/255, 250/255, major ? 0.65 : 0.45);
                    ctx.lineWidth = major ? 1.4 : 1.0;
                    ctx.beginPath();
                    ctx.moveTo(p.x, p.y);
                    ctx.lineTo(p.x - p.nx * len, p.y - p.ny * len);
                    ctx.stroke();
                }
            }
            Component.onCompleted: requestPaint()
        }

        Text {
            anchors.centerIn: parent
            text: Qt.formatTime(root.now, "HH:mm")
            color: "#F2F7FF"
            font.pixelSize: 50
            font.family: "Inter"
            font.weight: Font.Bold
            style: Text.Raised
            styleColor: Qt.rgba(4/255, 8/255, 18/255, 0.85)
        }
    }
}

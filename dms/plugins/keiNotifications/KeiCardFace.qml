import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import qs.Common
import "face.js" as Face

// rosto e risca lateral de um cartão da central; o texto e os botões são do DMS
Item {
    id: f
    property var card: null
    readonly property var data_: card?.notificationData ?? null
    readonly property bool critical: data_?.urgency === NotificationUrgency.Critical
    objectName: "keiFace"
    width: 74
    height: parent?.height ?? 0
    clip: true
    Image {
        x: 3
        width: 71
        height: Math.min(parent.height, 170)
        source: f.data_ ? Face.url(f.data_, f.critical, Quickshell.env("HOME")) : ""
        fillMode: Image.PreserveAspectCrop
        mipmap: true
    }
    Rectangle {
        width: 3
        height: parent.height
        color: f.critical ? Theme.error : "#ff7ab8"
    }
}

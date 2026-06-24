import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ApplicationWindow {
    id: root
    visible: true
    width: 420
    height: Math.max(300, 80 + appColumn.implicitHeight + 40)
    minimumWidth: 320
    title: qsTr("App Launcher")

    background: Rectangle {
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#1e1e2e" }
            GradientStop { position: 1.0; color: "#2a2a3e" }
        }
    }

    ColumnLayout {
        id: appColumn
        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
            topMargin: 32
            leftMargin: 32
            rightMargin: 32
        }
        spacing: 0

        Label {
            Layout.alignment: Qt.AlignHCenter
            text: qsTr("App Launcher")
            font.pixelSize: 22
            font.bold: true
            color: "#cdd6f4"
            bottomPadding: 8
        }

        Label {
            Layout.alignment: Qt.AlignHCenter
            text: qsTr("Select an application to launch")
            font.pixelSize: 12
            color: "#6c7086"
            bottomPadding: 24
        }

        // No apps loaded state
        Label {
            Layout.alignment: Qt.AlignHCenter
            visible: appLauncher.apps.length === 0
            text: qsTr("No apps found in apps.json")
            font.pixelSize: 13
            color: "#f38ba8"
        }

        Repeater {
            model: appLauncher.apps

            delegate: Rectangle {
                Layout.fillWidth: true
                Layout.bottomMargin: 10
                height: 52
                radius: 10
                color: mouseArea.containsMouse
                       ? (mouseArea.pressed ? "#45475a" : "#313244")
                       : "#1e1e2e"
                border.color: mouseArea.containsMouse ? "#89b4fa" : "#45475a"
                border.width: 1

                Behavior on color { ColorAnimation { duration: 120 } }
                Behavior on border.color { ColorAnimation { duration: 120 } }

                RowLayout {
                    anchors {
                        verticalCenter: parent.verticalCenter
                        left: parent.left
                        right: parent.right
                        leftMargin: 18
                        rightMargin: 18
                    }
                    spacing: 12

                    Rectangle {
                        width: 32; height: 32
                        radius: 8
                        color: "#89b4fa"
                        opacity: 0.15

                        Label {
                            anchors.centerIn: parent
                            text: modelData.name.charAt(0).toUpperCase()
                            font.pixelSize: 15
                            font.bold: true
                            color: "#89b4fa"
                        }
                    }

                    ColumnLayout {
                        spacing: 2

                        Label {
                            text: modelData.name
                            font.pixelSize: 14
                            font.bold: true
                            color: "#cdd6f4"
                        }

                        Label {
                            text: modelData.path
                            font.pixelSize: 10
                            color: "#6c7086"
                            elide: Text.ElideMiddle
                            Layout.maximumWidth: root.width - 160
                        }
                    }

                    Item { Layout.fillWidth: true }

                    Label {
                        text: "▶"
                        font.pixelSize: 14
                        color: mouseArea.containsMouse ? "#89b4fa" : "#45475a"
                        Behavior on color { ColorAnimation { duration: 120 } }
                    }
                }

                MouseArea {
                    id: mouseArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: appLauncher.launch(modelData.path)
                }
            }
        }

        Item { height: 8 }
    }
}

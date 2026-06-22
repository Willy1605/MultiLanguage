import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ApplicationWindow {
    id: root
    visible: true
    width: 860
    height: 600
    title: qsTr("Tool Launcher")

    property string activeLang: currentLang

    // ── Top toolbar ────────────────────────────────────────────
    header: ToolBar {
        background: Rectangle { color: "#2c3e50" }

        RowLayout {
            anchors { fill: parent; leftMargin: 16; rightMargin: 12 }
            spacing: 6

            Label {
                text: qsTr("Tool Launcher")
                font { pixelSize: 15; bold: true }
                color: "white"
                Layout.alignment: Qt.AlignVCenter
            }

            Item { Layout.fillWidth: true }

            Button {
                text: "EN"
                flat: true
                Layout.alignment: Qt.AlignVCenter
                font.bold: root.activeLang === "en"
                opacity: root.activeLang === "en" ? 1.0 : 0.55
                palette.buttonText: "white"
                onClicked: { languageSwitcher.setLanguage("en"); root.activeLang = "en" }
            }
            Button {
                text: "TR"
                flat: true
                Layout.alignment: Qt.AlignVCenter
                font.bold: root.activeLang === "tr"
                opacity: root.activeLang === "tr" ? 1.0 : 0.55
                palette.buttonText: "white"
                onClicked: { languageSwitcher.setLanguage("tr"); root.activeLang = "tr" }
            }
        }
    }

    // ── Main layout ─────────────────────────────────────────────
    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // ── Tab bar ───────────────────────────────────────────────
        TabBar {
            id: tabBar
            Layout.fillWidth: true

            // Fixed "Launcher" home tab
            TabButton {
                text: qsTr("Launcher")
                font.pixelSize: 13
            }

            // One tab per running tool
            Repeater {
                model: toolLauncher.openedTools

                delegate: TabButton {
                    id: toolTabBtn
                    required property var modelData

                    leftPadding: 12
                    rightPadding: 6

                    contentItem: RowLayout {
                        spacing: 4

                        Label {
                            text: toolTabBtn.modelData.icon + "  " + toolTabBtn.modelData.name
                            font.pixelSize: 13
                            color: toolTabBtn.checked ? "#1a1a2e" : "#555"
                            elide: Text.ElideRight
                            Layout.maximumWidth: 130
                            Layout.alignment: Qt.AlignVCenter
                        }

                        // Close button ─────────────────────────────
                        Rectangle {
                            width: 20; height: 20
                            radius: 10
                            color: closeArea.containsMouse ? "#e74c3c" : "transparent"
                            Layout.alignment: Qt.AlignVCenter

                            Behavior on color { ColorAnimation { duration: 100 } }

                            Label {
                                anchors.centerIn: parent
                                text: "✕"       // ✕
                                font.pixelSize: 9
                                color: closeArea.containsMouse ? "white" : "#888"
                            }

                            MouseArea {
                                id: closeArea
                                anchors.fill: parent
                                hoverEnabled: true
                                propagateComposedEvents: false
                                onClicked: function(mouse) {
                                    mouse.accepted = true
                                    toolLauncher.closeTool(toolTabBtn.modelData.id)
                                }
                            }
                        }
                    }
                }
            }
        }

        // ── Page stack ────────────────────────────────────────────
        StackLayout {
            id: contentStack
            Layout.fillWidth: true
            Layout.fillHeight: true
            currentIndex: tabBar.currentIndex

            // ── Index 0 : Launcher grid ───────────────────────────
            ScrollView {
                id: launcherScroll
                clip: true
                contentWidth: availableWidth

                background: Rectangle { color: "#f0f2f5" }

                Flow {
                    width: launcherScroll.availableWidth
                    padding: 28
                    spacing: 22

                    Repeater {
                        model: toolLauncher.tools

                        delegate: Rectangle {
                            required property var modelData

                            width: 160
                            height: 160
                            radius: 14
                            color: modelData.color
                            opacity: cardArea.containsMouse ? 0.82 : 1.0

                            Behavior on opacity { NumberAnimation { duration: 130 } }

                            // Subtle drop shadow via inner border
                            Rectangle {
                                anchors.fill: parent
                                radius: parent.radius
                                color: "transparent"
                                border { color: Qt.rgba(0,0,0,0.12); width: 1 }
                            }

                            ColumnLayout {
                                anchors.centerIn: parent
                                spacing: 10

                                Label {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: modelData.icon
                                    font.pixelSize: 44
                                }

                                Label {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: modelData.name
                                    font { pixelSize: 14; bold: true }
                                    color: "white"
                                }

                                Label {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: qsTr("Click to launch")
                                    font.pixelSize: 11
                                    color: "#ddd"
                                }
                            }

                            MouseArea {
                                id: cardArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: toolLauncher.launchTool(modelData.id)
                            }
                        }
                    }
                }
            }

            // ── Indices 1+ : Running-tool status pages ────────────
            Repeater {
                model: toolLauncher.openedTools

                delegate: Item {
                    required property var modelData

                    Rectangle {
                        anchors { fill: parent; margins: 36 }
                        radius: 18
                        color: "white"
                        border { color: "#e0e0e0"; width: 1 }

                        ColumnLayout {
                            anchors.centerIn: parent
                            spacing: 22

                            Label {
                                Layout.alignment: Qt.AlignHCenter
                                text: modelData.icon
                                font.pixelSize: 76
                            }

                            Label {
                                Layout.alignment: Qt.AlignHCenter
                                text: modelData.name
                                font { pixelSize: 26; bold: true }
                                color: "#2c3e50"
                            }

                            // "Running" badge with pulsing dot
                            Rectangle {
                                Layout.alignment: Qt.AlignHCenter
                                width: badgeRow.implicitWidth + 28
                                height: 34
                                radius: 17
                                color: "#e8f5e9"
                                border { color: "#a5d6a7"; width: 1 }

                                RowLayout {
                                    id: badgeRow
                                    anchors.centerIn: parent
                                    spacing: 8

                                    Rectangle {
                                        width: 10; height: 10; radius: 5
                                        color: "#4caf50"

                                        SequentialAnimation on opacity {
                                            loops: Animation.Infinite
                                            NumberAnimation { to: 0.2; duration: 700; easing.type: Easing.InOutSine }
                                            NumberAnimation { to: 1.0; duration: 700; easing.type: Easing.InOutSine }
                                        }
                                    }

                                    Label {
                                        text: qsTr("Running")
                                        font.pixelSize: 14
                                        color: "#2e7d32"
                                    }
                                }
                            }

                            // Executable path hint
                            Label {
                                Layout.alignment: Qt.AlignHCenter
                                text: modelData.path
                                font.pixelSize: 11
                                color: "#aaa"
                                font.family: "Consolas"
                            }

                            Button {
                                Layout.alignment: Qt.AlignHCenter
                                text: qsTr("Close Tool")
                                onClicked: toolLauncher.closeTool(modelData.id)
                            }
                        }
                    }
                }
            }
        }
    }

    // ── React to tool lifecycle events ───────────────────────────
    Connections {
        target: toolLauncher

        // Switch to the newly opened tool's tab
        function onToolOpened(id) {
            const tools = toolLauncher.openedTools
            for (let i = 0; i < tools.length; i++) {
                if (tools[i].id === id) {
                    tabBar.currentIndex = i + 1   // +1 because index 0 is Launcher
                    return
                }
            }
        }

        // Clamp currentIndex if a tool tab was removed behind the cursor
        function onOpenedToolsChanged() {
            if (tabBar.currentIndex >= tabBar.count)
                tabBar.currentIndex = Math.max(0, tabBar.count - 1)
        }
    }
}

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ApplicationWindow {
    id: root
    visible: true
    width: 480
    height: 340
    title: qsTr("Multi-Language Demo")

    // Track active language; updated from C++ via context property
    property string activeLang: currentLang

    background: Rectangle { color: "#f5f5f5" }

    ColumnLayout {
        anchors.centerIn: parent
        spacing: 20

        // ── App title ──────────────────────────────────────────
        Label {
            Layout.alignment: Qt.AlignHCenter
            text: qsTr("Welcome!")
            font.pixelSize: 28
            font.bold: true
            color: "#2c3e50"
        }

        // ── Greeting message ───────────────────────────────────
        Label {
            Layout.alignment: Qt.AlignHCenter
            text: qsTr("Please select your preferred language below.")
            font.pixelSize: 14
            color: "#555"
            wrapMode: Text.WordWrap
            horizontalAlignment: Text.AlignHCenter
        }

        // ── Language toggle buttons ────────────────────────────
        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 12

            Button {
                text: "English"
                highlighted: root.activeLang === "en"
                onClicked: {
                    languageSwitcher.setLanguage("en")
                    root.activeLang = "en"
                }
            }

            Button {
                text: "Türkçe"
                highlighted: root.activeLang === "tr"
                onClicked: {
                    languageSwitcher.setLanguage("tr")
                    root.activeLang = "tr"
                }
            }
        }

        // ── Divider ────────────────────────────────────────────
        Rectangle {
            Layout.fillWidth: true
            height: 1
            color: "#ddd"
        }

        // ── Sample form with Qt widgets ────────────────────────
        GridLayout {
            columns: 2
            columnSpacing: 16
            rowSpacing: 10
            Layout.alignment: Qt.AlignHCenter

            Label { text: qsTr("Name:"); color: "#333" }
            TextField {
                placeholderText: qsTr("Enter your name")
                implicitWidth: 200
            }

            Label { text: qsTr("Email:"); color: "#333" }
            TextField {
                placeholderText: qsTr("Enter your email")
                implicitWidth: 200
            }
        }

        // ── Action button ──────────────────────────────────────
        Button {
            Layout.alignment: Qt.AlignHCenter
            text: qsTr("Submit")
            onClicked: confirmDialog.open()
        }
    }

    // ── Confirmation dialog ────────────────────────────────────
    Dialog {
        id: confirmDialog
        anchors.centerIn: parent
        title: qsTr("Confirmation")
        modal: true
        standardButtons: Dialog.Ok | Dialog.Cancel

        Label {
            text: qsTr("Are you sure you want to submit?")
        }
    }
}

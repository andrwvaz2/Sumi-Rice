import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtMultimedia
import SddmComponents 2.0

Rectangle {
    id: root
    width: 1920
    height: 1080
    color: "#000000"

    readonly property string fontName: config.Font || "JetBrainsMono Nerd Font"
    readonly property color accentColor: config.AccentColor || "#e03c3c"
    readonly property color urgentColor: config.UrgentColor || "#ff3b3b"
    readonly property color cardColor: config.CardColor || "#000000"
    readonly property color borderColor: config.BorderColor || "#2b2424"
    readonly property color inkColor: config.InkColor || "#141312"
    readonly property color mutedInkColor: config.MutedInkColor || "#5e5a55"
    readonly property color textColor: config.TextColor || "#f1dedc"
    readonly property color mutedTextColor: config.MutedTextColor || "#8e8484"

    property int userIndex: userModel.lastIndex >= 0 ? userModel.lastIndex : 0
    property int sessionIndex: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
    property string errorText: ""
    property bool loggingIn: false

    function currentUserName() {
        if (userModel.count === 0) return ""
        return userModel.data(userModel.index(userIndex, 0), Qt.UserRole + 1)
            || userModel.lastUser || ""
    }

    function currentSessionName() {
        if (sessionModel.count === 0) return "niri"
        return sessionModel.data(sessionModel.index(sessionIndex, 0), Qt.UserRole + 4)
            || sessionModel.data(sessionModel.index(sessionIndex, 0), Qt.DisplayRole)
            || "niri"
    }

    function doLogin() {
        if (loggingIn) return
        var u = currentUserName()
        if (!u || passwordInput.text.length === 0) {
            errorText = "ingresa tu contraseña"
            shakeAnim.restart()
            return
        }
        errorText = ""
        loggingIn = true
        sddm.login(u, passwordInput.text, sessionIndex)
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            loggingIn = false
            errorText = "contraseña incorrecta"
            passwordInput.text = ""
            passwordInput.forceActiveFocus()
            shakeAnim.restart()
        }
        function onLoginSucceeded() {
            errorText = ""
        }
    }

    // ── Fondo: pintura sumi-e estática + vídeo vivo encima ──
    Image {
        id: posterBg
        anchors.fill: parent
        source: config.BackgroundImage || "background.jpg"
        fillMode: Image.PreserveAspectCrop
        smooth: true
    }

    VideoOutput {
        id: videoOut
        anchors.fill: parent
        fillMode: VideoOutput.PreserveAspectCrop
        visible: mediaPlayer.playbackState === MediaPlayer.PlayingState
    }

    MediaPlayer {
        id: mediaPlayer
        source: config.BackgroundVideo || "background.mp4"
        videoOutput: videoOut
        loops: MediaPlayer.Infinite
        autoPlay: true
    }

    // ── Bloque superior izquierdo: inscripción reloj + tarjeta OLED ──
    Column {
        id: mainColumn
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.leftMargin: 86
        anchors.topMargin: 72
        spacing: 22
        opacity: 0

        NumberAnimation on opacity {
            from: 0
            to: 1
            duration: 420
            easing.type: Easing.OutCubic
            running: true
        }

        // Reloj + fecha en tinta sobre el papel blanco
        Column {
            spacing: 4

            Text {
                id: clockText
                text: Qt.formatTime(new Date(), "HH:mm")
                font.family: root.fontName
                font.pixelSize: 64
                font.weight: Font.Bold
                color: root.inkColor
            }

            Text {
                id: dateText
                text: {
                    var d = Qt.formatDate(new Date(), "dddd, dd MMM")
                    return "墨 · " + d.charAt(0).toUpperCase() + d.slice(1)
                }
                font.family: root.fontName
                font.pixelSize: 18
                font.weight: Font.Medium
                color: root.mutedInkColor
            }
        }

        Timer {
            interval: 1000
            running: true
            repeat: true
            onTriggered: {
                var now = new Date()
                clockText.text = Qt.formatTime(now, "HH:mm")
                var d = Qt.formatDate(now, "dddd, dd MMM")
                dateText.text = "墨 · " + d.charAt(0).toUpperCase() + d.slice(1)
            }
        }

        // Tarjeta de inicio de sesión OLED Sumi
        Rectangle {
            id: loginCard
            width: 356
            height: cardCol.implicitHeight + 36
            radius: 14
            color: Qt.rgba(root.cardColor.r, root.cardColor.g, root.cardColor.b, 0.91)
            border.width: 1
            border.color: root.errorText.length > 0 ? root.urgentColor : root.borderColor

            property real shakeOffset: 0
            transform: Translate { x: loginCard.shakeOffset }

            SequentialAnimation {
                id: shakeAnim
                NumberAnimation { target: loginCard; property: "shakeOffset"; to: -10; duration: 45 }
                NumberAnimation { target: loginCard; property: "shakeOffset"; to: 10; duration: 55 }
                NumberAnimation { target: loginCard; property: "shakeOffset"; to: -7; duration: 50 }
                NumberAnimation { target: loginCard; property: "shakeOffset"; to: 7; duration: 50 }
                NumberAnimation { target: loginCard; property: "shakeOffset"; to: 0; duration: 45 }
            }

            Column {
                id: cardCol
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 18
                spacing: 14

                // Fila usuario
                RowLayout {
                    width: parent.width

                    Rectangle {
                        width: 8
                        height: 8
                        radius: 4
                        color: root.accentColor
                    }

                    Text {
                        text: root.currentUserName()
                        font.family: root.fontName
                        font.pixelSize: 14
                        font.weight: Font.DemiBold
                        color: root.textColor
                        Layout.fillWidth: true
                    }

                    Rectangle {
                        visible: userModel.count > 1
                        width: switchLbl.implicitWidth + 16
                        height: 24
                        radius: 6
                        color: userArea.containsMouse ? Qt.rgba(root.accentColor.r, root.accentColor.g, root.accentColor.b, 0.20) : "#0f0f0f"
                        border.width: 1
                        border.color: userArea.containsMouse ? root.accentColor : root.borderColor

                        Text {
                            id: switchLbl
                            anchors.centerIn: parent
                            text: "cambiar"
                            font.family: root.fontName
                            font.pixelSize: 10
                            color: root.mutedTextColor
                        }

                        MouseArea {
                            id: userArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.userIndex = (root.userIndex + 1) % userModel.count
                        }
                    }
                }

                // Campo de contraseña con flores carmesí (✿)
                Rectangle {
                    id: pwBox
                    width: parent.width
                    height: 46
                    radius: 10
                    color: "#0a0a0a"
                    border.width: 1.5
                    border.color: root.errorText.length > 0
                        ? root.urgentColor
                        : (passwordInput.activeFocus ? root.accentColor : root.borderColor)

                    TextInput {
                        id: passwordInput
                        anchors.left: parent.left
                        anchors.right: submitBtn.left
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        anchors.leftMargin: 14
                        anchors.rightMargin: 8
                        verticalAlignment: TextInput.AlignVCenter
                        echoMode: TextInput.Password
                        passwordCharacter: "✿"
                        font.family: root.fontName
                        font.pixelSize: 15
                        color: root.accentColor
                        selectionColor: Qt.rgba(root.accentColor.r, root.accentColor.g, root.accentColor.b, 0.35)
                        selectedTextColor: "#ffffff"
                        clip: true
                        focus: true

                        Keys.onReturnPressed: root.doLogin()
                        Keys.onEnterPressed: root.doLogin()
                        onTextChanged: if (root.errorText.length > 0) root.errorText = ""
                    }

                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: 14
                        anchors.verticalCenter: parent.verticalCenter
                        text: "contraseña"
                        font.family: root.fontName
                        font.pixelSize: 13
                        color: root.mutedTextColor
                        visible: passwordInput.text.length === 0
                    }

                    Rectangle {
                        id: submitBtn
                        anchors.right: parent.right
                        anchors.rightMargin: 6
                        anchors.verticalCenter: parent.verticalCenter
                        width: 34
                        height: 34
                        radius: 8
                        color: submitArea.containsMouse
                            ? root.accentColor
                            : Qt.rgba(root.accentColor.r, root.accentColor.g, root.accentColor.b, 0.20)

                        Text {
                            anchors.centerIn: parent
                            text: root.loggingIn ? "…" : "→"
                            font.family: root.fontName
                            font.pixelSize: 16
                            font.weight: Font.Bold
                            color: submitArea.containsMouse ? "#ffffff" : root.accentColor
                        }

                        MouseArea {
                            id: submitArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.doLogin()
                        }
                    }
                }

                // Mensaje de error / estado
                Text {
                    visible: root.errorText.length > 0
                    text: root.errorText
                    font.family: root.fontName
                    font.pixelSize: 11
                    color: root.urgentColor
                }
            }
        }
    }

    // ── Isla inferior izquierda: selector de sesión ──
    Rectangle {
        id: sessionPill
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.leftMargin: 28
        anchors.bottomMargin: 24
        width: sessionRow.implicitWidth + 24
        height: 36
        radius: 10
        color: Qt.rgba(root.cardColor.r, root.cardColor.g, root.cardColor.b, 0.90)
        border.width: 1
        border.color: sessionArea.containsMouse ? root.accentColor : root.borderColor

        Row {
            id: sessionRow
            anchors.centerIn: parent
            spacing: 8

            Text {
                text: "墨"
                font.family: root.fontName
                font.pixelSize: 12
                font.weight: Font.Bold
                color: root.accentColor
            }

            Text {
                text: root.currentSessionName()
                font.family: root.fontName
                font.pixelSize: 12
                color: root.textColor
            }
        }

        MouseArea {
            id: sessionArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (sessionModel.count > 0)
                    root.sessionIndex = (root.sessionIndex + 1) % sessionModel.count
            }
        }
    }

    // ── Isla inferior derecha: energía ──
    Rectangle {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.rightMargin: 28
        anchors.bottomMargin: 24
        width: powerRow.implicitWidth + 16
        height: 36
        radius: 10
        color: Qt.rgba(root.cardColor.r, root.cardColor.g, root.cardColor.b, 0.90)
        border.width: 1
        border.color: root.borderColor

        Row {
            id: powerRow
            anchors.centerIn: parent
            spacing: 6

            Repeater {
                model: [
                    { label: "󰤄 Suspender", action: "suspend", enabled: sddm.canSuspend, danger: false },
                    { label: "󰜉 Reiniciar", action: "reboot",  enabled: sddm.canReboot,  danger: true  },
                    { label: "󰐥 Apagar",    action: "power",   enabled: sddm.canPowerOff, danger: true }
                ]

                Rectangle {
                    visible: modelData.enabled
                    width: pText.implicitWidth + 16
                    height: 26
                    radius: 7
                    color: pArea.containsMouse
                        ? (modelData.danger
                            ? Qt.rgba(root.urgentColor.r, root.urgentColor.g, root.urgentColor.b, 0.22)
                            : Qt.rgba(root.accentColor.r, root.accentColor.g, root.accentColor.b, 0.16))
                        : "transparent"

                    Text {
                        id: pText
                        anchors.centerIn: parent
                        text: modelData.label
                        font.family: root.fontName
                        font.pixelSize: 11
                        color: pArea.containsMouse
                            ? (modelData.danger ? root.urgentColor : root.accentColor)
                            : root.mutedTextColor
                    }

                    MouseArea {
                        id: pArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (modelData.action === "suspend") sddm.suspend()
                            else if (modelData.action === "reboot") sddm.reboot()
                            else if (modelData.action === "power") sddm.powerOff()
                        }
                    }
                }
            }
        }
    }

    Component.onCompleted: passwordInput.forceActiveFocus()
}

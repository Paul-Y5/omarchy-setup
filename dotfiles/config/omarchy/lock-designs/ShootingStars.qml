// Starry lock screen with shooting stars streaking across the sky.
import QtQuick
import qs.Commons
import qs.Commons as Commons
import "../plugins/io.github.sirjul1337.lock-explorer/designs"

DesignBase {
  id: lock
  inputItem: field.input
  shakeOnFail: true

  readonly property int shooters: 4

  function scatter(seed) {
    var v = Math.sin(seed * 12.9898 + 4.1414) * 43758.5453
    return v - Math.floor(v)
  }

  Wallpaper { anchors.fill: parent; lock: lock; blur: 0.0; dim: 0.3; vignetteTop: 0.4; vignetteMiddle: 0.1; vignetteBottom: 0.5 }

  MouseArea {
    anchors.fill: parent
    hoverEnabled: true
    onClicked: { lock.wakeRequested(); lock.forcePasswordFocus() }
    onPositionChanged: lock.wakeRequested()
  }

  Typing { lock: lock }

  // Twinkling stars
  Repeater {
    model: 90
    delegate: Rectangle {
      required property int index
      readonly property real seed: index + 1
      width: 1 + lock.scatter(seed * 3) * 2
      height: width
      radius: width / 2
      x: lock.width * lock.scatter(seed)
      y: lock.height * lock.scatter(seed * 7)
      color: lock.withAlpha(Commons.Color.lock.text, 0.15 + lock.scatter(seed * 11) * 0.4)

      SequentialAnimation on opacity {
        loops: Animation.Infinite
        running: lock.visible
        NumberAnimation { to: 0.3; duration: 1200 + Math.round(lock.scatter(seed * 5) * 2600) }
        NumberAnimation { to: 1.0; duration: 1200 + Math.round(lock.scatter(seed * 13) * 2600) }
      }
    }
  }

  // Shooting stars: each slot waits a random time, then streaks diagonally.
  Repeater {
    model: lock.shooters
    delegate: Item {
      id: shooter
      required property int index
      property real angle: 30
      property real travel: 500
      property real startX: 0
      property real startY: 0
      x: startX
      y: startY
      opacity: 0
      rotation: angle

      // Glowing tail fading behind the head
      Rectangle {
        id: tail
        width: 170
        height: 2
        radius: 1
        anchors.right: head.horizontalCenter
        anchors.verticalCenter: head.verticalCenter
        gradient: Gradient {
          orientation: Gradient.Horizontal
          GradientStop { position: 0.0; color: "transparent" }
          GradientStop { position: 1.0; color: "#ffffff" }
        }
      }
      Rectangle {
        id: head
        width: 5
        height: 5
        radius: 2.5
        color: "#ffffff"
      }

      function launch() {
        angle = 20 + Math.random() * 25
        travel = lock.width * (0.3 + Math.random() * 0.25)
        startX = lock.width * (0.05 + Math.random() * 0.75)
        startY = lock.height * (0.02 + Math.random() * 0.4)
        flight.restart()
      }

      ParallelAnimation {
        id: flight
        NumberAnimation { target: shooter; property: "x"; from: shooter.startX
          to: shooter.startX + shooter.travel * Math.cos(shooter.angle * Math.PI / 180)
          duration: 900; easing.type: Easing.InQuad }
        NumberAnimation { target: shooter; property: "y"; from: shooter.startY
          to: shooter.startY + shooter.travel * Math.sin(shooter.angle * Math.PI / 180)
          duration: 900; easing.type: Easing.InQuad }
        SequentialAnimation {
          NumberAnimation { target: shooter; property: "opacity"; from: 0; to: 1; duration: 150 }
          NumberAnimation { target: shooter; property: "opacity"; to: 0; duration: 750 }
        }
      }

      Timer {
        interval: 1200 + Math.random() * 4500 + shooter.index * 900
        running: lock.visible
        repeat: true
        onTriggered: { interval = 1500 + Math.random() * 5000; shooter.launch() }
      }
    }
  }

  Column {
    anchors.horizontalCenter: parent.horizontalCenter
    anchors.top: parent.top
    anchors.topMargin: Math.round(lock.height * 0.1)
    spacing: 6

    Text {
      anchors.horizontalCenter: parent.horizontalCenter
      text: lock.clock("HH:mm")
      color: Commons.Color.lock.text
      font.family: Commons.Style.font.family
      font.pixelSize: Math.round(Commons.Style.font.baseSize * 7)
      font.weight: Font.Light
      font.letterSpacing: 4
    }
    Text {
      anchors.horizontalCenter: parent.horizontalCenter
      text: Qt.formatDate(lock.now, "dddd d MMMM").toUpperCase()
      color: lock.withAlpha(Commons.Color.lock.text, 0.65)
      font.family: Commons.Style.font.family
      font.pixelSize: Commons.Style.font.bodySmall
      font.letterSpacing: 5
    }
  }

  PasswordField {
    id: field
    lock: lock
    anchors.horizontalCenter: parent.horizontalCenter
    anchors.bottom: parent.bottom
    anchors.bottomMargin: Math.round(lock.height * 0.12)
    width: 380
    height: 54
    radius: height / 2
    showLockGlyph: false
    shakeOnFail: false
    placeholder: "Password"
    color: lock.withAlpha(Commons.Color.lock.background, 0.55)
  }
}

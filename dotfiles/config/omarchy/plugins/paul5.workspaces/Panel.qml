import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Ui

// Small popup editor for the workspace labels shown in Workspaces.qml.
// Opened from the pencil button next to the workspace numbers.
Panel {
  id: root
  moduleName: "paul5.workspaces"
  ipcTarget: ""
  manageIpc: false

  property var anchorItem: null
  property var hostWidget: null
  readonly property var barIdentity: hostWidget || root

  readonly property color contentForeground: root.barForeground

  function open() {
    refreshFields()
    root.controller.show()
  }

  function close() {
    root.controller.hide()
  }

  function toggle() {
    if (root.opened) root.close()
    else root.open()
  }

  function currentLabels() {
    var source = root.setting("labels", {})
    var copy = {}
    for (var key in source) copy[key] = source[key]
    return copy
  }

  // Applied locally first so the bar updates on the edit itself; the
  // shell.json write comes back through the bar as the same value.
  function persistLabels(labels) {
    var entry = { id: root.moduleName }
    for (var existing in root.settings) if (existing !== "id") entry[existing] = root.settings[existing]
    entry.labels = labels

    root.settings = entry
    if (root.hostWidget && "settings" in root.hostWidget) root.hostWidget.settings = entry
    if (root.bar && root.bar.shell && typeof root.bar.shell.updateEntryInline === "function")
      root.bar.shell.updateEntryInline(root.moduleName, entry)
  }

  function setLabel(id, text) {
    var labels = currentLabels()
    var trimmed = String(text || "").trim()
    if (trimmed === "") delete labels[String(id)]
    else labels[String(id)] = trimmed
    persistLabels(labels)
  }

  function refreshFields() {
    var labels = currentLabels()
    for (var i = 1; i <= 10; i++) {
      var f = fieldRepeater.itemAt(i - 1)
      if (f && f.field) f.field.text = labels[String(i)] || ""
    }
  }

  readonly property bool anyFieldFocused: {
    for (var i = 0; i < fieldRepeater.count; i++) {
      var f = fieldRepeater.itemAt(i)
      if (f && f.field && f.field.activeFocus) return true
    }
    return false
  }

  KeyboardPanel {
    id: panel
    anchorItem: root.anchorItem
    owner: root.barIdentity
    bar: root.bar
    open: root.opened
    centerOnBar: true
    focusTarget: keyCatcher
    contentWidth: panel.fittedContentWidth(Style.space(220))
    contentHeight: panel.fittedContentHeight(column.implicitHeight)

    PanelKeyCatcher {
      id: keyCatcher
      anchors.fill: parent
      blocked: root.anyFieldFocused
      onCloseRequested: root.close()

      Flickable {
        id: scroll
        anchors.fill: parent
        contentWidth: column.width
        contentHeight: column.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        interactive: contentHeight > height

        Column {
          id: column
          width: scroll.width
          spacing: Style.space(6)

          Text {
            textFormat: Text.PlainText
            text: "WORKSPACE NAMES"
            color: Qt.darker(root.contentForeground, 1.5)
            font.family: Style.font.family
            font.pixelSize: Style.font.bodySmall
            font.letterSpacing: 1
            font.bold: true
          }

          Repeater {
            id: fieldRepeater
            model: 10

            Row {
              id: fieldRow
              required property int modelData
              readonly property int wsId: modelData + 1
              readonly property alias field: input

              width: column.width
              spacing: Style.space(8)

              Text {
                textFormat: Text.PlainText
                width: Style.space(18)
                anchors.verticalCenter: parent.verticalCenter
                horizontalAlignment: Text.AlignHCenter
                text: fieldRow.wsId === 10 ? "0" : String(fieldRow.wsId)
                color: root.contentForeground
                font.family: Style.font.family
                font.pixelSize: Style.font.body
              }

              TextField {
                id: input
                width: fieldRow.width - Style.space(26)
                foreground: root.contentForeground
                placeholderText: "(sem nome)"
                onEditingFinished: root.setLabel(fieldRow.wsId, text)
              }
            }
          }

          Item { width: 1; height: Style.space(2) }

          Button {
            text: "Fechar"
            bordered: true
            foreground: root.contentForeground
            onClicked: root.close()
          }
        }
      }
    }
  }
}

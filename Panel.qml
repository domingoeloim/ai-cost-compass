import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import qs.Ui as Ui
import "Model.js" as Model

Panel {
  id: root
  moduleName: "io.github.domingoeloim.ai-cost-compass"
  ipcTarget: "io.github.domingoeloim.ai-cost-compass.panel"
  manageIpc: true

  property var projects: []
  property var installedSkills: []
  property var agents: ({ hermes: false, opencode: false })
  property var goUsage: null
  property int selectedProjectIndex: -1
  property string selectedAgent: "OpenCode"
  property string copiedLabel: ""
  property double nowMs: Date.now()

  readonly property string home: Quickshell.env("HOME") || ""
  readonly property string pluginDir: home + "/.config/omarchy/plugins/io.github.domingoeloim.ai-cost-compass"
  readonly property string stateDir: (Quickshell.env("XDG_STATE_HOME") || home + "/.local/state")
  readonly property string usageFile: stateDir + "/omarchy/agents/usage/opencode.json"
  readonly property var project: selectedProjectIndex >= 0 && selectedProjectIndex < projects.length ? projects[selectedProjectIndex] : null
  readonly property var projectOptions: {
    var options = [{ value: "", label: projects.length ? "Choisir un projet" : "Aucun projet trouvé" }]
    for (var i = 0; i < projects.length; i++) options.push({ value: String(projects[i].path), label: projects[i].name })
    return options
  }
  readonly property var recommendedSkills: Model.skillsForStack(installedSkills, project ? project.stack : [])
  readonly property bool peak: Model.isPeakAt(nowMs)
  readonly property double nextOffPeakMs: Model.nextOffPeak(nowMs)
  readonly property color ink: Commons.Color.popups.text
  readonly property color muted: Commons.Color.muted
  readonly property color canvas: Commons.Color.popups.background
  readonly property color surface: Qt.lighter(canvas, 1.045)
  readonly property color elevated: Qt.lighter(canvas, 1.09)
  readonly property color accent: "#78a197"
  readonly property color primary: "#496f64"
  readonly property color green: "#8eaa9b"
  readonly property color orange: "#c28b6d"
  readonly property color shadow: Qt.darker(canvas, 1.55)
  readonly property color highlight: Qt.lighter(canvas, 1.3)
  readonly property color outline: Qt.rgba(ink.r, ink.g, ink.b, 0.14)

  implicitWidth: trigger.implicitWidth
  implicitHeight: trigger.implicitHeight

  function scanProjects() {
    if (!projectScan.running) projectScan.running = true
  }

  function applyScan(raw) {
    try {
      var result = JSON.parse(raw)
      projects = result.projects || []
      installedSkills = result.skills || []
      agents = result.agents || agents
      if (selectedProjectIndex >= projects.length) selectedProjectIndex = -1
    } catch (error) {
      projects = []
      installedSkills = []
    }
  }

  function copyPrompt(kind) {
    var text = kind === "start"
      ? Model.promptStart(project, selectedAgent, recommendedSkills)
      : Model.promptEnd(project, recommendedSkills)
    Quickshell.execDetached(["bash", "-c", "printf %s " + Util.shellQuote(text) + " | wl-copy"])
    copiedLabel = kind === "start" ? "Début copié" : "Fin copiée"
    copiedReset.restart()
  }

  function resetCopyLabel() { copiedLabel = "" }

  Component.onCompleted: {
    scanProjects()
    usage.reload()
  }

  Timer {
    interval: 60000
    running: true
    repeat: true
    onTriggered: root.nowMs = Date.now()
  }

  Timer {
    interval: 300000
    running: true
    repeat: true
    onTriggered: root.scanProjects()
  }

  Timer {
    id: copiedReset
    interval: 1800
    onTriggered: root.resetCopyLabel()
  }

  Process {
    id: projectScan
    command: ["python3", root.pluginDir + "/project_scan.py"]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: root.applyScan(text)
    }
  }

  FileView {
    id: usage
    path: root.usageFile
    watchChanges: true
    printErrors: false
    onLoaded: {
      root.goUsage = Model.parseGoUsage(text())
    }
    onFileChanged: reload()
    onLoadFailed: root.goUsage = null
  }

  BarIconButton {
    id: trigger
    bar: root.bar
    text: "\uf544"
    slotSize: Style.bar.iconSlot
    tooltipText: "AI Cost Compass"
    onPressed: function(buttonCode) { root.toggle() }
  }

  KeyboardPanel {
    id: panel
    anchorItem: trigger
    owner: root
    bar: root.bar
    open: root.opened
    focusTarget: scroll
    contentWidth: Style.space(480)
    contentHeight: panel.fittedContentHeight(Style.space(740), Style.space(800))

    Flickable {
      id: scroll
      width: parent ? parent.width : panel.contentWidth
      height: panel.contentHeight
      contentWidth: width
      contentHeight: layout.implicitHeight
      clip: true
      boundsBehavior: Flickable.StopAtBounds

      ColumnLayout {
        id: layout
        width: scroll.width
        spacing: Style.space(12)

        RowLayout {
          Layout.fillWidth: true
          spacing: Style.space(12)
          ColumnLayout {
            spacing: 2
            Text { text: "DeepSeek"; color: root.ink; font.family: Style.font.family; font.pixelSize: Style.font.title; font.weight: Font.DemiBold }
            Text { text: "Tarifs API · heures de pointe UTC"; color: root.muted; font.family: Style.font.family; font.pixelSize: Style.font.caption }
          }
          Item { Layout.fillWidth: true }
          Rectangle {
            radius: 12
            color: root.peak ? Qt.rgba(root.orange.r, root.orange.g, root.orange.b, 0.15) : Qt.rgba(root.green.r, root.green.g, root.green.b, 0.15)
            border.width: 1
            border.color: root.peak ? Qt.rgba(root.orange.r, root.orange.g, root.orange.b, 0.32) : Qt.rgba(root.green.r, root.green.g, root.green.b, 0.32)
            implicitWidth: statusText.implicitWidth + 24
            implicitHeight: 34
            Text { id: statusText; anchors.centerIn: parent; text: root.peak ? "Heure de pointe" : "Heure creuse"; color: root.peak ? root.orange : root.green; font.pixelSize: 12; font.weight: Font.DemiBold }
          }
        }

        SoftSurface {
          Layout.fillWidth: true
          implicitHeight: 124
          cornerRadius: 20
          contentPadding: Style.space(16)
          surfaceColor: root.canvas
          shadowColor: root.shadow
          highlightColor: root.highlight
          RowLayout {
            anchors.fill: parent
            spacing: Style.space(16)
            ColumnLayout {
              Layout.fillWidth: true
              spacing: 7
              Text { text: root.peak ? "Attends le tarif réduit" : "Tu es au tarif réduit"; color: root.ink; font.pixelSize: 20; font.weight: Font.DemiBold; wrapMode: Text.WordWrap }
              Text {
                text: root.peak ? "Prochaine baisse à " + Model.formatHours(root.nextOffPeakMs) + " · heure locale" : "Jusqu’à 50 % de moins sur l’API DeepSeek."
                color: root.muted; font.pixelSize: 13; wrapMode: Text.WordWrap
              }
            }
            Rectangle {
              Layout.preferredWidth: 82
              Layout.preferredHeight: 82
              radius: 41
              color: root.surface
              border.width: 1
              border.color: root.outline
              Column {
                anchors.centerIn: parent
                spacing: 2
                Text { anchors.horizontalCenter: parent.horizontalCenter; text: "−50 %"; color: root.ink; font.pixelSize: 21; font.weight: Font.DemiBold }
                Text { anchors.horizontalCenter: parent.horizontalCenter; text: "maximum"; color: root.muted; font.pixelSize: 11 }
              }
            }
          }
        }

        SoftSurface {
          Layout.fillWidth: true
          implicitHeight: 76
          cornerRadius: 16
          contentPadding: Style.space(12)
          surfaceColor: root.canvas
          shadowColor: root.shadow
          highlightColor: root.highlight
          ColumnLayout {
            anchors.fill: parent
            spacing: Style.space(6)
            Row {
              Layout.fillWidth: true
              height: 20
              spacing: 3
              readonly property real trackWidth: width - spacing * 4
              Rectangle { width: parent.trackWidth / 24; height: parent.height; radius: 5; color: root.elevated }
              Rectangle {
                width: parent.trackWidth * 3 / 24; height: parent.height; radius: 5
                color: Qt.rgba(root.orange.r, root.orange.g, root.orange.b, 0.2)
                Text { anchors.centerIn: parent; text: "01–04"; color: root.orange; font.pixelSize: 11; font.weight: Font.DemiBold }
              }
              Rectangle { width: parent.trackWidth * 2 / 24; height: parent.height; radius: 5; color: root.elevated }
              Rectangle {
                width: parent.trackWidth * 4 / 24; height: parent.height; radius: 5
                color: Qt.rgba(root.orange.r, root.orange.g, root.orange.b, 0.2)
                Text { anchors.centerIn: parent; text: "06–10"; color: root.orange; font.pixelSize: 11; font.weight: Font.DemiBold }
              }
              Rectangle { width: parent.trackWidth * 14 / 24; height: parent.height; radius: 5; color: root.elevated }
            }
            RowLayout {
              Layout.fillWidth: true
              Text { text: "00 h"; color: root.muted; font.pixelSize: 11 }
              Item { Layout.fillWidth: true }
              Text { text: "Créneaux de pointe · UTC · lun–ven"; color: root.muted; font.pixelSize: 11 }
              Item { Layout.fillWidth: true }
              Text { text: "24 h"; color: root.muted; font.pixelSize: 11 }
            }
          }
        }

        RowLayout {
          Layout.fillWidth: true
          spacing: Style.space(8)
          Text { text: "Tarifs API"; color: root.ink; font.pixelSize: 14; font.weight: Font.DemiBold }
          Item { Layout.fillWidth: true }
          Text { text: "USD · 1 M tokens"; color: root.muted; font.pixelSize: 11 }
        }

        RowLayout {
          Layout.fillWidth: true
          spacing: Style.space(10)
          Repeater {
            model: Model.PRICES
            delegate: SoftSurface {
              required property var modelData
              Layout.fillWidth: true
              Layout.preferredHeight: 132
              cornerRadius: 16
              contentPadding: Style.space(12)
              surfaceColor: root.canvas
              shadowColor: root.shadow
              highlightColor: root.highlight
              ColumnLayout {
                anchors.fill: parent
                spacing: Style.space(5)
                Text { text: modelData.name; color: root.ink; font.pixelSize: 13; font.weight: Font.DemiBold; wrapMode: Text.WordWrap; Layout.fillWidth: true }
                Text { text: "Entrée  $" + modelData.input.toFixed(3); color: root.muted; font.pixelSize: 12; Layout.fillWidth: true }
                Text { text: "Cache  $" + modelData.cached.toFixed(3); color: root.muted; font.pixelSize: 12; Layout.fillWidth: true }
                Text { text: "Sortie  $" + modelData.output.toFixed(2); color: root.ink; font.pixelSize: 13; font.weight: Font.Medium }
                Item { Layout.fillHeight: true }
                Text { text: "−50 % hors pointe"; color: root.green; font.pixelSize: 12; font.weight: Font.DemiBold }
              }
            }
          }
        }

        SoftSurface {
          Layout.fillWidth: true
          implicitHeight: 128
          cornerRadius: 16
          contentPadding: Style.space(12)
          surfaceColor: root.canvas
          shadowColor: root.shadow
          highlightColor: root.highlight
          ColumnLayout {
            anchors.fill: parent
            spacing: Style.space(8)
            RowLayout {
              Layout.fillWidth: true
              Text { text: "OpenCode Go"; color: root.ink; font.pixelSize: 14; font.weight: Font.DemiBold }
              Item { Layout.fillWidth: true }
              Text { text: "Forfait · quotas restants"; color: root.muted; font.pixelSize: 11 }
            }
            RowLayout {
              Layout.fillWidth: true
              spacing: Style.space(8)
              Repeater {
                model: [
                  { label: "5 heures", usage: root.goUsage ? root.goUsage.rolling : null },
                  { label: "Semaine", usage: root.goUsage ? root.goUsage.weekly : null },
                  { label: "Mois", usage: root.goUsage ? root.goUsage.monthly : null }
                ]
                delegate: Rectangle {
                  required property var modelData
                  Layout.fillWidth: true
                  Layout.preferredHeight: 48
                  radius: 12
                  color: root.surface
                  border.width: 1
                  border.color: root.outline
                  Column {
                    anchors.centerIn: parent
                    spacing: 2
                    Text { anchors.horizontalCenter: parent.horizontalCenter; text: modelData.label; color: root.muted; font.pixelSize: 11 }
                    Text { anchors.horizontalCenter: parent.horizontalCenter; text: modelData.usage ? Math.round(modelData.usage.remaining) + "%" : "—"; color: root.ink; font.pixelSize: 13; font.weight: Font.DemiBold }
                  }
                }
              }
            }
            Text { text: "Le forfait reste fixe ; les heures creuses concernent l’API DeepSeek."; color: root.muted; font.pixelSize: 11; wrapMode: Text.WordWrap; Layout.fillWidth: true }
          }
        }

        RowLayout {
          Layout.fillWidth: true
          Text { text: "Tes projets"; color: root.ink; font.pixelSize: 14; font.weight: Font.DemiBold }
          Item { Layout.fillWidth: true }
          Ui.Button {
            text: "Actualiser"
            iconText: "↻"
            foreground: root.ink
            background: root.canvas
            accent: root.accent
            bordered: true
            height: 42
            fontSize: Style.font.caption
            onClicked: root.scanProjects()
          }
        }

        RowLayout {
          Layout.fillWidth: true
          spacing: Style.space(12)
          ColumnLayout {
            Layout.fillWidth: true
            spacing: Style.space(5)
            Text { text: "Projet"; color: root.muted; font.pixelSize: 12 }
            Ui.Dropdown {
              Layout.fillWidth: true
              options: root.projectOptions
              value: root.project ? String(root.project.path) : ""
              foreground: root.ink
              background: root.canvas
              popupBorder: root.outline
              accent: root.accent
              rowHeight: 44
              showLabel: false
              onChanged: function(value) {
                for (var i = 0; i < root.projects.length; i++) {
                  if (String(root.projects[i].path) === value) {
                    root.selectedProjectIndex = i
                    break
                  }
                }
              }
            }
          }
          ColumnLayout {
            Layout.preferredWidth: 140
            spacing: Style.space(5)
            Text { text: "Agent"; color: root.muted; font.pixelSize: 12 }
            Ui.Dropdown {
              Layout.fillWidth: true
              options: ["OpenCode", "Hermes"]
              value: root.selectedAgent
              foreground: root.ink
              background: root.canvas
              popupBorder: root.outline
              accent: root.accent
              rowHeight: 44
              showLabel: false
              onChanged: function(value) { root.selectedAgent = value }
            }
          }
        }

        Text {
          Layout.fillWidth: true
          text: "Disponibles · OpenCode " + (root.agents.opencode ? "✓" : "—") + " · Hermes " + (root.agents.hermes ? "✓" : "—")
          color: root.muted; font.pixelSize: 12; wrapMode: Text.WordWrap
        }

        SoftSurface {
          Layout.fillWidth: true
          implicitHeight: projectColumn.implicitHeight + Style.space(28)
          cornerRadius: 18
          contentPadding: Style.space(14)
          surfaceColor: root.canvas
          shadowColor: root.shadow
          highlightColor: root.highlight
          ColumnLayout {
            id: projectColumn
            anchors.fill: parent
            spacing: Style.space(8)
            Text {
              text: root.project ? root.project.name : "Choisis un projet"
              color: root.ink; font.pixelSize: 14; font.weight: Font.DemiBold; Layout.fillWidth: true; elide: Text.ElideRight
            }
            Text {
              text: root.project ? root.project.stack.join("  ·  ") + (root.project.git ? "  ·  Git" : "") + (root.project.hasInstructions ? "  ·  AGENTS.md" : "") : "Les dossiers de ~/Projects apparaîtront ici."
              color: root.muted; font.pixelSize: 12; Layout.fillWidth: true; wrapMode: Text.WordWrap
            }
            Text {
              text: root.recommendedSkills.length ? "Skills conseillés  ·  " + root.recommendedSkills.join(" · ") : "Aucun skill associé détecté parmi ceux installés."
              color: root.accent; font.pixelSize: 12; Layout.fillWidth: true; wrapMode: Text.WordWrap
            }
            RowLayout {
              Layout.fillWidth: true
              spacing: Style.space(8)
              Ui.Button {
                Layout.fillWidth: true
                text: root.copiedLabel === "Début copié" ? "Contexte copié" : "Copier au début"
                iconText: root.copiedLabel === "Début copié" ? "✓" : "⧉"
                enabled: !!root.project
                height: 46
                foreground: "#f2f5f3"
                background: root.primary
                accent: root.accent
                bordered: true
                focusable: true
                onClicked: root.copyPrompt("start")
              }
              Ui.Button {
                Layout.fillWidth: true
                text: root.copiedLabel === "Fin copiée" ? "Tâche copiée" : "Copier à la fin"
                iconText: root.copiedLabel === "Fin copiée" ? "✓" : "⧉"
                enabled: !!root.project
                height: 46
                foreground: root.ink
                background: root.surface
                accent: root.accent
                bordered: true
                focusable: true
                onClicked: root.copyPrompt("end")
              }
            }
          }
        }

        Text {
          Layout.fillWidth: true
          text: "Analyse locale des noms et marqueurs de projets. Rien n’est envoyé. Tarifs vérifiés le 04/12/2026."
          color: root.muted; font.pixelSize: 11; wrapMode: Text.WordWrap
        }
      }
    }
  }
}

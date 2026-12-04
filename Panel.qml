import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui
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
  readonly property var recommendedSkills: Model.skillsForStack(installedSkills, project ? project.stack : [])
  readonly property bool peak: Model.isPeakAt(nowMs)
  readonly property double nextOffPeakMs: Model.nextOffPeak(nowMs)
  readonly property color ink: bar && bar.barForeground.a > 0 ? bar.barForeground : (bar ? bar.foreground : Commons.Color.foreground)
  readonly property color muted: Qt.darker(ink, 1.6)
  readonly property color canvas: "#101214"
  readonly property color surface: "#191d20"
  readonly property color elevated: "#22282c"
  readonly property color accent: "#e5ff63"
  readonly property color green: "#67d79a"
  readonly property color orange: "#ffb86b"

  implicitWidth: trigger.implicitWidth
  implicitHeight: trigger.implicitHeight

  function open() { opened = true }
  function close() { opened = false }
  function openFromHotkey() { opened = true }
  function togglePanel() { opened = !opened }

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
    text: ""
    labelText: root.bar && root.bar.vertical ? "AI" : "AI " + (root.peak ? "PEAK" : "LOW")
    slotSize: Style.bar.iconSlot * (root.bar && root.bar.vertical ? 1 : 3.2)
    active: root.peak
    activeColor: root.orange
    tooltipText: root.peak ? "DeepSeek API : tarif de pointe · cliquer pour le prochain tarif réduit" : "DeepSeek API : tarif réduit · cliquer pour le planning"
    onPressed: function(buttonCode) { root.togglePanel() }
  }

  KeyboardPanel {
    id: panel
    anchorItem: trigger
    owner: root
    bar: root.bar
    open: root.opened
    focusTarget: scroll
    contentWidth: Style.space(500)
    contentHeight: panel.fittedContentHeight(Style.space(700), Style.space(760))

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
        spacing: Style.space(14)

        RowLayout {
          Layout.fillWidth: true
          spacing: Style.space(12)
          ColumnLayout {
            spacing: 2
            Text { text: "AI COST COMPASS"; color: root.ink; font.family: root.bar ? root.bar.fontFamily : Style.font.family; font.pixelSize: Style.font.title; font.weight: Font.Bold }
            Text { text: "DeepSeek · OpenCode Go · tes projets"; color: root.muted; font.family: root.bar ? root.bar.fontFamily : Style.font.family; font.pixelSize: Style.font.caption }
          }
          Item { Layout.fillWidth: true }
          Rectangle {
            radius: 9
            color: root.peak ? "#49351e" : "#183728"
            implicitWidth: statusText.implicitWidth + 20
            implicitHeight: 32
            Text { id: statusText; anchors.centerIn: parent; text: root.peak ? "TARIF HAUT" : "HEURE CREUSE"; color: root.peak ? root.orange : root.green; font.pixelSize: 11; font.weight: Font.Bold; font.letterSpacing: 0.6 }
          }
        }

        Rectangle {
          Layout.fillWidth: true
          implicitHeight: 138
          radius: 18
          color: root.canvas
          border.width: 1
          border.color: "#343c40"
          RowLayout {
            anchors.fill: parent
            anchors.margins: Style.space(18)
            spacing: Style.space(14)
            ColumnLayout {
              Layout.fillWidth: true
              spacing: 6
              Text { text: root.peak ? "Passe en heure creuse" : "Tu es déjà au tarif réduit"; color: root.ink; font.pixelSize: 20; font.weight: Font.DemiBold; wrapMode: Text.WordWrap }
              Text {
                text: root.peak ? "Prochaine baisse à " + Model.formatHours(root.nextOffPeakMs) + " · heure locale" : "Économise 50 % sur les tarifs API DeepSeek documentés."
                color: root.muted; font.pixelSize: 13; wrapMode: Text.WordWrap
              }
              Text { text: "Créneaux de pointe UTC : lun–ven · 01–04 h et 06–10 h"; color: root.ink; font.pixelSize: 11; opacity: 0.78 }
            }
            Rectangle {
              Layout.preferredWidth: 92
              Layout.preferredHeight: 92
              radius: 46
              color: "#202722"
              border.width: 2
              border.color: root.peak ? root.orange : root.accent
              Column {
                anchors.centerIn: parent
                spacing: 0
                Text { anchors.horizontalCenter: parent.horizontalCenter; text: "−50%"; color: root.accent; font.pixelSize: 23; font.weight: Font.Bold }
                Text { anchors.horizontalCenter: parent.horizontalCenter; text: "hors pointe"; color: root.ink; font.pixelSize: 9 }
              }
            }
          }
        }

        RowLayout {
          Layout.fillWidth: true
          Row {
            Layout.fillWidth: true
            height: 25
            spacing: 3
            readonly property real trackWidth: width - spacing * 4
            Rectangle { width: parent.trackWidth / 24; height: parent.height; radius: 5; color: "#183728" }
            Rectangle {
              width: parent.trackWidth * 3 / 24; height: parent.height; radius: 5; color: "#49351e"
              Text { anchors.centerIn: parent; text: "01–04"; color: root.orange; font.pixelSize: 9; font.weight: Font.DemiBold }
            }
            Rectangle { width: parent.trackWidth * 2 / 24; height: parent.height; radius: 5; color: "#183728" }
            Rectangle {
              width: parent.trackWidth * 4 / 24; height: parent.height; radius: 5; color: "#49351e"
              Text { anchors.centerIn: parent; text: "06–10"; color: root.orange; font.pixelSize: 9; font.weight: Font.DemiBold }
            }
            Rectangle { width: parent.trackWidth * 14 / 24; height: parent.height; radius: 5; color: "#183728" }
          }
        }

        RowLayout {
          Layout.fillWidth: true
          spacing: Style.space(8)
          Text { text: "PRIX DIRECTS DEEPSEEK"; color: root.ink; font.pixelSize: 12; font.weight: Font.Bold; font.letterSpacing: 0.7 }
          Item { Layout.fillWidth: true }
          Text { text: "USD / 1 M tokens"; color: root.muted; font.pixelSize: 10 }
        }

        RowLayout {
          Layout.fillWidth: true
          spacing: Style.space(10)
          Repeater {
            model: Model.PRICES
            delegate: Rectangle {
              required property var modelData
              Layout.fillWidth: true
              Layout.preferredHeight: 128
              radius: 14
              color: root.surface
              border.width: 1
              border.color: "#30383c"
              ColumnLayout {
                anchors.fill: parent
                anchors.margins: Style.space(12)
                spacing: 4
                Text { text: modelData.name; color: root.ink; font.pixelSize: 13; font.weight: Font.DemiBold; wrapMode: Text.WordWrap; Layout.fillWidth: true }
                Text { text: "Entrée  $" + modelData.input.toFixed(3) + "  ·  Cache  $" + modelData.cached.toFixed(3); color: root.muted; font.pixelSize: 10; wrapMode: Text.WordWrap; Layout.fillWidth: true }
                Text { text: "Sortie  $" + modelData.output.toFixed(2); color: root.ink; font.pixelSize: 12; font.weight: Font.Medium }
                Item { Layout.fillHeight: true }
                Text { text: "−50 % en heure creuse"; color: root.green; font.pixelSize: 10; font.weight: Font.Bold }
              }
            }
          }
        }

        Rectangle {
          Layout.fillWidth: true
          implicitHeight: 96
          radius: 14
          color: root.elevated
          ColumnLayout {
            anchors.fill: parent
            anchors.margins: Style.space(12)
            spacing: 7
            RowLayout {
              Layout.fillWidth: true
              Text { text: "OpenCode Go"; color: root.ink; font.pixelSize: 13; font.weight: Font.DemiBold }
              Item { Layout.fillWidth: true }
              Text { text: "ABONNEMENT · QUOTAS"; color: root.accent; font.pixelSize: 9; font.weight: Font.Bold; font.letterSpacing: 0.5 }
            }
            Text {
              Layout.fillWidth: true
              text: root.goUsage && root.goUsage.monthly
                ? "Mensuel " + Math.round(root.goUsage.monthly.remaining) + "% restant  ·  Semaine " + (root.goUsage.weekly ? Math.round(root.goUsage.weekly.remaining) : "—") + "%  ·  5 h " + (root.goUsage.rolling ? Math.round(root.goUsage.rolling.remaining) : "—") + "%"
                : "Quota Go local indisponible · active le relevé Agents d’Omarchy"
              color: root.muted; font.pixelSize: 11; wrapMode: Text.WordWrap
            }
            Text { text: "Le forfait Go est fixe : les heures creuses réduisent le coût API direct, pas le prix mensuel Go."; color: root.ink; font.pixelSize: 10; opacity: 0.8; wrapMode: Text.WordWrap; Layout.fillWidth: true }
          }
        }

        RowLayout {
          Layout.fillWidth: true
          Text { text: "PROMPTS PAR PROJET"; color: root.ink; font.pixelSize: 12; font.weight: Font.Bold; font.letterSpacing: 0.7 }
          Item { Layout.fillWidth: true }
          Controls.Button {
            text: "Actualiser"
            onClicked: root.scanProjects()
            contentItem: Text { text: parent.text; color: root.accent; font.pixelSize: 10; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
            background: Rectangle { color: "#252b2e"; radius: 8; border.color: "#41494d" }
          }
        }

        RowLayout {
          Layout.fillWidth: true
          spacing: Style.space(8)
          Controls.ComboBox {
            id: projectPicker
            Layout.fillWidth: true
            model: root.projects
            textRole: "name"
            currentIndex: root.projects.length ? root.selectedProjectIndex : -1
            displayText: currentIndex < 0 ? "Choisir un projet…" : currentText
            onActivated: root.selectedProjectIndex = currentIndex
            implicitHeight: 40
          }
          Controls.ComboBox {
            Layout.preferredWidth: 132
            model: ["OpenCode", "Hermes"]
            currentIndex: root.selectedAgent === "Hermes" ? 1 : 0
            onActivated: root.selectedAgent = currentText
            implicitHeight: 40
          }
        }

        Text {
          Layout.fillWidth: true
          text: "Agents installés : OpenCode " + (root.agents.opencode ? "✓" : "—") + "  ·  Hermes " + (root.agents.hermes ? "✓" : "—") +
            "   |   Début : contexte, règles, skills. Fin : tâche, critères, vérification."
          color: root.muted; font.pixelSize: 10; wrapMode: Text.WordWrap
        }

        Rectangle {
          Layout.fillWidth: true
          implicitHeight: projectColumn.implicitHeight + Style.space(24)
          radius: 14
          color: root.surface
          border.width: 1
          border.color: "#30383c"
          ColumnLayout {
            id: projectColumn
            anchors.fill: parent
            anchors.margins: Style.space(12)
            spacing: 8
            Text {
              text: root.project ? root.project.name : "Choisis un projet dans ~/Projects"
              color: root.ink; font.pixelSize: 14; font.weight: Font.DemiBold; Layout.fillWidth: true; elide: Text.ElideRight
            }
            Text {
              text: root.project ? root.project.stack.join("  ·  ") + (root.project.git ? "  ·  Git" : "") + (root.project.hasInstructions ? "  ·  AGENTS.md" : "") : "Ajoute un dossier de projet pour générer des prompts adaptés."
              color: root.muted; font.pixelSize: 10; Layout.fillWidth: true; wrapMode: Text.WordWrap
            }
            Text {
              text: root.recommendedSkills.length ? "Skills installés : " + root.recommendedSkills.join(" · ") : "Aucun skill détecté pour cette stack parmi tes skills installés."
              color: root.accent; font.pixelSize: 10; Layout.fillWidth: true; wrapMode: Text.WordWrap
            }
            RowLayout {
              Layout.fillWidth: true
              spacing: Style.space(8)
              Controls.Button {
                Layout.fillWidth: true
                text: root.copiedLabel === "Début copié" ? "✓ Copié" : "▣  Prompt de début"
                enabled: !!root.project
                onClicked: root.copyPrompt("start")
                contentItem: Text { text: parent.text; color: root.canvas; font.pixelSize: 11; font.weight: Font.Bold; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                background: Rectangle { color: parent.enabled ? root.accent : "#5d6540"; radius: 9 }
              }
              Controls.Button {
                Layout.fillWidth: true
                text: root.copiedLabel === "Fin copiée" ? "✓ Copié" : "▣  Prompt de fin"
                enabled: !!root.project
                onClicked: root.copyPrompt("end")
                contentItem: Text { text: parent.text; color: root.ink; font.pixelSize: 11; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                background: Rectangle { color: root.elevated; radius: 9; border.color: "#41494d" }
              }
            }
          }
        }

        Text {
          Layout.fillWidth: true
              text: "Noms de dossiers et marqueurs de stack lus localement. Aucun code source, secret ni prompt envoyé. Tarifs DeepSeek vérifiés le 04/12/2026 · jours fériés chinois connus couverts jusqu’à fin 2026."
          color: root.muted; font.pixelSize: 9; wrapMode: Text.WordWrap
        }
      }
    }
  }
}

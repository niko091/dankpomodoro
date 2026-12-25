import QtQuick
import QtQuick.Layouts
import qs.Common
import qs.Modules.Plugins
import qs.DCommon.Widgets
import "Pomodoro.js" as Logic

PluginComponent {
    id: root
    layerNamespacePlugin: "pomodoro-timer-plus-plus"
    popoutWidth: Theme.fontSizeMedium * 28 + Theme.spacingS
    readonly property var daemon: pluginService?.pluginDaemonInstances[pluginId] ?? null
    enabled: daemon !== null
    readonly property var timer: daemon?.timer ?? Logic.Pomodoro.createTimer("work", 25)
    readonly property var timerPresets: daemon?.timerPresets ?? []
    readonly property bool showStopwatch: daemon?.showStopwatch ?? false
    readonly property string selectedTimerKey: daemon?.workMode === "stopwatch" ? "stopwatch" : (daemon?.activePreset.id ?? "")
    readonly property string selectedTimerLabel: selectedTimerKey === "stopwatch" ? I18n.trFor("dankPomodoroTimerPlusPlus", "Stopwatch") : (daemon?.activePreset.label ?? "")
    readonly property string sessionMessage: daemon?.sessionMessage ?? ""
    readonly property var quickActionKeys: Logic.Pomodoro.quickActions(pluginData)
    readonly property bool showBarText: pluginData.showBarText ?? true
    readonly property bool isWorkSession: Logic.Pomodoro.isWorkMode(timer.mode)
    readonly property bool hasUnrecordedWork: Logic.Pomodoro.hasUnrecordedWork(timer)
    readonly property real displayMs: Logic.Pomodoro.displayMs(timer)
    readonly property var history: daemon?.history ?? ({})
    readonly property var sessionStats: daemon?.sessionStats ?? Logic.Pomodoro.cleanSessionStats({})
    readonly property int dailyGoalMinutes: Logic.Pomodoro.dailyGoal(pluginData.dailyGoalMinutes)
    readonly property int streakMinimumMinutes: Logic.Pomodoro.validDuration(pluginData.streakMinimumMinutes, 1)
    property var today: new Date()
    property alias dashboardVisible: dashboard.shouldBeVisible
    property alias grouping: dashboard.grouping
    property alias chartPage: dashboard.chartPage
    readonly property alias dashboardWindow: dashboard
    readonly property int todayMinutes: history[Logic.Pomodoro.dateKey(today)] || 0
    readonly property int streakDays: Logic.Pomodoro.streak(history, today, streakMinimumMinutes)
    readonly property int totalMinutes: Logic.Pomodoro.totalMinutes(history)
    readonly property var last7DaysData: Logic.Pomodoro.chart(history, today, "days", 0, 7)
    readonly property var dashboardData: dashboard.chartData
    readonly property bool canGoBack: dashboard.canGoBack
    Timer {
        objectName: "housekeepingTimer"
        interval: 60000
        repeat: true
        triggeredOnStart: true
        running: root.surfaceLive || root.interactionActive || root.dashboardVisible
        onTriggered: {
            const now = new Date();
            if (Logic.Pomodoro.dateKey(now) !== Logic.Pomodoro.dateKey(root.today))
                root.today = now;
        }
    }
    function getStateColor() {
        return root.isWorkSession ? Theme.primary : root.timer.mode === "longBreak" ? Theme.warning : Theme.info;
    }

    function openDashboard() {
        root.closePopout();
        dashboard.open();
    }

    PomodoroDashboard {
        id: dashboard
        objectName: "pomodoroDashboard"
        history: root.history
        sessionStats: root.sessionStats
        today: root.today
        dailyGoalMinutes: root.dailyGoalMinutes
        streakMinimumMinutes: root.streakMinimumMinutes
        targetScreen: root.parentScreen
    }
    function getStateIcon() {
        return root.timer.mode === "stopwatch" ? "timer" : root.timer.mode === "work" ? "work" : root.timer.mode === "longBreak" ? "weekend" : "coffee";
    }

    horizontalBarPill: Component {
        Row {
            spacing: Theme.spacingXS
            anchors.verticalCenter: parent.verticalCenter

            DIcon {
                objectName: "barTimerIcon"
                name: root.getStateIcon()
                size: root.iconSize
                color: Theme.widgetIconColor
                anchors.verticalCenter: parent.verticalCenter
            }

            NumericText {
                objectName: "barTimerText"
                text: Logic.Pomodoro.formatTime(root.displayMs)
                font.features: ({
                        "tnum": 1
                    })
                isMonospace: false
                font.pixelSize: root.textSize
                font.weight: Font.Medium
                color: Theme.widgetTextColor
                anchors.verticalCenter: parent.verticalCenter
                visible: root.showBarText
            }
        }
    }

    verticalBarPill: Component {
        Column {
            spacing: Theme.hairline(Screen.devicePixelRatio)
            anchors.horizontalCenter: parent.horizontalCenter

            DIcon {
                objectName: "barTimerIcon"
                name: root.getStateIcon()
                size: root.iconSize
                color: Theme.widgetIconColor
                anchors.horizontalCenter: parent.horizontalCenter
            }

            NumericText {
                objectName: "barTimerText"
                visible: root.showBarText
                text: Logic.Pomodoro.formatTime(root.displayMs, true)
                isMonospace: false
                font.features: ({ "tnum": 1 })
                font.pixelSize: root.textSize
                font.weight: Font.Medium
                color: Theme.widgetTextColor
                horizontalAlignment: Text.AlignHCenter
                anchors.horizontalCenter: parent.horizontalCenter
            }
        }
    }

    popoutContent: Component {
        PopoutComponent {
            id: timerPopout
            headerText: I18n.trFor("dankPomodoroTimerPlusPlus", "Pomodoro Timer++")
            detailsText: I18n.trFor("dankPomodoroTimerPlusPlus", "%1 min today").arg(root.todayMinutes) + "  •  " + (root.streakDays === 1 ? I18n.trFor("dankPomodoroTimerPlusPlus", "Streak: 1 day") : I18n.trFor("dankPomodoroTimerPlusPlus", "Streak: %1 days").arg(root.streakDays)) + "  •  " + root.selectedTimerLabel
            headerActions: Component {
                Item {
                    width: presetButton.controlSize
                    height: width
                    PomodoroIconButton {
                        id: presetButton
                        objectName: "presetSelectorButton"
                        controlSize: Theme.iconSizeLarge
                        iconSize: Theme.iconSizeMedium
                        iconName: "tune"
                        tooltipText: I18n.trFor("dankPomodoroTimerPlusPlus", "Choose Pomodoro timer")
                        Accessible.name: I18n.trFor("dankPomodoroTimerPlusPlus", "Choose Pomodoro timer")
                        onClicked: {
                            presetMenu.currentValue = root.selectedTimerKey;
                            presetMenu.openDropdownMenu();
                        }
                    }
                    DDropdown {
                        id: presetMenu
                        objectName: "presetMenu"
                        transientSurfaceTracker: timerPopout.parentPopout?.transientSurfaceTracker ?? null
                        showTrigger: false
                        popupAnchorItem: presetButton
                        focusReturnTarget: presetButton
                        alignPopupRight: true
                        dropdownWidth: Theme.iconSizeLarge * 5
                        currentValue: root.selectedTimerKey
                        options: root.timerPresets.map(preset => preset.label).concat(root.showStopwatch ? [I18n.trFor("dankPomodoroTimerPlusPlus", "Stopwatch")] : [])
                        optionValues: root.timerPresets.map(preset => preset.id).concat(root.showStopwatch ? ["stopwatch"] : [])
                        onValueChanged: value => root.daemon?.selectPreset(value)
                    }
                }
            }
            Column {
                width: parent.width
                spacing: Theme.spacingM
                Column {
                    width: parent.width
                    spacing: Theme.spacingM
                    Item {
                        width: parent.width
                        height: Math.min(width, 5 * Theme.fontSizeDisplay)
                        Rectangle {
                            id: ring
                            objectName: "timerRing"
                            width: parent.height
                            height: width
                            radius: width / 2
                            anchors.centerIn: parent
                            color: "transparent"
                            border.width: Theme.spacingS
                            border.color: Qt.alpha(root.getStateColor(), 0.2)
                            Canvas {
                                id: progressCanvas
                                renderStrategy: Canvas.Cooperative
                                width: Math.max(0, ring.width - 2 * ring.border.width)
                                height: width
                                anchors.centerIn: parent
                                onPaint: {
                                    const ctx = getContext("2d");
                                    ctx.clearRect(0, 0, width, height);
                                    if (width <= ring.border.width)
                                        return;
                                    ctx.lineWidth = ring.border.width;
                                    ctx.strokeStyle = root.getStateColor();
                                    ctx.beginPath();
                                    const progress = root.timer.mode === "stopwatch" ? 1 : root.timer.durationMs > 0 ? root.timer.remainingMs / root.timer.durationMs : 0;
                                    ctx.arc(width / 2, height / 2, (width - ring.border.width) / 2, -Math.PI / 2, -Math.PI / 2 + 2 * Math.PI * progress, false);
                                    ctx.stroke();
                                }
                                Connections {
                                    target: root
                                    function onTimerChanged() {
                                        progressCanvas.requestPaint();
                                    }
                                }
                            }
                            Column {
                                anchors.centerIn: parent
                                spacing: Theme.spacingXS
                                StyledText {
                                    text: Logic.Pomodoro.formatTime(root.displayMs)
                                    font.pixelSize: Theme.fontSizeDisplay
                                    font.weight: Font.Bold
                                    color: root.getStateColor()
                                    anchors.horizontalCenter: parent.horizontalCenter
                                }
                                StyledText {
                                    text: root.timer.mode === "stopwatch" ? I18n.trFor("dankPomodoroTimerPlusPlus", "Stopwatch") : root.timer.mode === "work" ? I18n.trFor("dankPomodoroTimerPlusPlus", "Work") : root.timer.mode === "longBreak" ? I18n.trFor("dankPomodoroTimerPlusPlus", "Long break") : I18n.trFor("dankPomodoroTimerPlusPlus", "Short break")
                                    font.pixelSize: Theme.fontSizeMedium
                                    color: Theme.surfaceVariantText
                                    anchors.horizontalCenter: parent.horizontalCenter
                                }
                            }
                        }
                    }
                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: Theme.spacingM
                        PomodoroIconButton {
                            objectName: "playPauseButton"
                            iconName: root.timer.running ? "pause" : "play_arrow"
                            iconSize: Theme.iconSizeLarge
                            textColor: root.getStateColor()
                            tooltipText: root.timer.running ? I18n.trFor("dankPomodoroTimerPlusPlus", "Pause") : I18n.trFor("dankPomodoroTimerPlusPlus", "Start")
                            onClicked: root.daemon?.toggleTimer()
                        }
                        PomodoroIconButton {
                            objectName: "recordSessionButton"
                            iconName: "save"
                            tooltipText: I18n.trFor("dankPomodoroTimerPlusPlus", "Record session")
                            enabled: root.isWorkSession && !!root.daemon && root.hasUnrecordedWork
                            onClicked: root.daemon?.registerSession()
                        }
                        PomodoroIconButton {
                            objectName: "resetButton"
                            iconName: "refresh"
                            tooltipText: I18n.trFor("dankPomodoroTimerPlusPlus", "Reset")
                            onClicked: root.daemon?.resetTimer()
                        }
                    }
                    StyledText {
                        width: parent.width
                        visible: root.sessionMessage.length > 0
                        text: root.sessionMessage
                        font.pixelSize: Theme.fontSizeSmall
                        color: Theme.surfaceVariantText
                        wrapMode: Text.WordWrap
                    }
                }
                Column {
                    id: quickActionSection
                    width: parent.width
                    spacing: Theme.spacingS
                    visible: root.quickActionKeys.length > 0
                    StyledText {
                        text: I18n.trFor("dankPomodoroTimerPlusPlus", "Quick Actions")
                        font.pixelSize: Theme.fontSizeSmall
                        color: Theme.surfaceVariantText
                    }
                    GridLayout {
                        id: quickActions
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: Math.min(parent.width, implicitWidth)
                        columns: root.quickActionKeys.length > 3 ? 2 : Math.max(1, root.quickActionKeys.length)
                        columnSpacing: Theme.spacingS
                        rowSpacing: Theme.spacingS
                        Repeater {
                            model: root.quickActionKeys
                            DButton {
                                required property string modelData
                                objectName: "quickAction-" + modelData
                                Layout.alignment: Qt.AlignHCenter
                                Layout.minimumWidth: 0
                                maximumWidth: quickActionSection.width
                                horizontalPadding: Theme.spacingS
                                iconSize: Theme.iconSizeSmall
                                wrapText: false
                                buttonHeight: Theme.iconSizeLarge
                                variant: "filled"
                                text: {
                                    switch (modelData) {
                                    case "work":
                                        return I18n.trFor("dankPomodoroTimerPlusPlus", "Work");
                                    case "shortBreak":
                                        return I18n.trFor("dankPomodoroTimerPlusPlus", "Short break");
                                    case "longBreak":
                                        return I18n.trFor("dankPomodoroTimerPlusPlus", "Long break");
                                    default:
                                        return I18n.trFor("dankPomodoroTimerPlusPlus", "Dashboard");
                                    }
                                }
                                iconName: modelData === "work" ? "work" : modelData === "shortBreak" ? "coffee" : modelData === "longBreak" ? "weekend" : "bar_chart"
                                enabled: modelData === "dashboard" || !root.hasUnrecordedWork
                                onClicked: {
                                    if (modelData === "dashboard")
                                        root.openDashboard();
                                    else
                                        root.daemon?.selectMode(modelData, false);
                                }
                            }
                        }
                    }
                }
                Column {
                    width: parent.width
                    spacing: Theme.spacingS
                    StyledText {
                        text: I18n.trFor("dankPomodoroTimerPlusPlus", "Last 7 days")
                        font.pixelSize: Theme.fontSizeSmall
                        color: Theme.surfaceVariantText
                    }
                    MinuteChart {
                        objectName: "recentChart"
                        width: parent.width
                        bars: root.last7DaysData
                    }
                }
            }
        }
    }
}

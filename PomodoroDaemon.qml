import QtQuick
import Quickshell
import Quickshell.Io
import qs.Common
import qs.Services
import qs.Widgets
import "Pomodoro.js" as Logic

Item {
    id: root
    required property string pluginId
    required property var pluginService
    readonly property var pluginData: SettingsData.getPluginSettingsForPlugin(pluginId)
    readonly property var timerPresets: Logic.Pomodoro.parsePresets(pluginData.timerProfiles ?? pluginData.timerPresets, pluginData.longBreakDuration, selectedPresetKey)
    property string selectedPresetKey: ""
    readonly property var activePreset: Logic.Pomodoro.activePreset(timerPresets, selectedPresetKey)
    readonly property bool showStopwatch: pluginData.showStopwatch ?? true
    readonly property string workMode: showStopwatch && selectedPresetKey === "stopwatch" ? "stopwatch" : "work"
    readonly property int workDuration: activePreset.workMinutes
    readonly property int shortBreakDuration: activePreset.breakMinutes
    readonly property int longBreakDuration: activePreset.longBreakMinutes
    property bool ready: false
    readonly property bool autoStartBreaks: pluginData.autoStartBreaks ?? false
    readonly property bool autoStartPomodoros: pluginData.autoStartPomodoros ?? false
    readonly property bool autoSetDND: pluginData.autoSetDND ?? false
    readonly property bool playCompletionSound: pluginData.playCompletionSound ?? true
    readonly property var timer: globalTimer.value
    readonly property bool isWorkSession: Logic.Pomodoro.isWorkMode(timer.mode)
    property var history: ({})
    property var sessionStats: Logic.Pomodoro.cleanSessionStats({})
    property string sessionMessageKind: ""
    property int recordedMinutes: 0
    readonly property string sessionMessage: {
        switch (sessionMessageKind) {
        case "switchMode":
            return I18n.trFor("dankPomodoroTimerPlusPlus", "Record or reset the session before switching modes.");
        case "reset":
            return I18n.trFor("dankPomodoroTimerPlusPlus", "Session reset");
        case "saved":
            return I18n.trFor("dankPomodoroTimerPlusPlus", "Session recorded: %1 min").arg(recordedMinutes);
        case "tooShort":
            return I18n.trFor("dankPomodoroTimerPlusPlus", "Session shorter than one minute: 0 min saved");
        default:
            return "";
        }
    }
    Component.onCompleted: {
        loadHistory();
        ready = true;
        if (isWorkSession)
            applyWorkSelection();
        else
            updateDuration(root.timer.mode, durationForMode(root.timer.mode));
        setDND(timer.running);
    }
    onWorkDurationChanged: applyWorkSelection()
    onWorkModeChanged: applyWorkSelection()
    onShortBreakDurationChanged: updateDuration("shortBreak", shortBreakDuration)
    onLongBreakDurationChanged: updateDuration("longBreak", longBreakDuration)

    function durationForMode(mode) {
        return Logic.Pomodoro.durationForMode(mode, activePreset, longBreakDuration);
    }

    function loadHistory() {
        if (pluginService) {
            history = Logic.Pomodoro.cleanHistory(pluginService.loadPluginState(root.pluginId, "minutesByDay", {}));
            sessionStats = Logic.Pomodoro.cleanSessionStats(pluginService.loadPluginState(root.pluginId, "sessionStats", {}));
            selectedPresetKey = pluginService.loadPluginState(root.pluginId, "activePreset", "");
        }
    }

    function selectPreset(key) {
        if (key === "stopwatch" && !root.showStopwatch)
            return;
        if (key !== "stopwatch" && !root.timerPresets.some(preset => preset.id === key))
            return;
        pluginService.savePluginState(root.pluginId, "activePreset", key);
        if (key === "stopwatch" && !root.isWorkSession)
            selectMode("stopwatch", false);
    }

    function applyWorkSelection() {
        if (!ready || !globalTimer || !root.timer || !root.isWorkSession)
            return;
        globalTimer.set(Logic.Pomodoro.changeWorkMode(root.timer, workMode, workDuration, Date.now()));
        if (root.timer.mode === "work" && root.timer.running && root.timer.remainingMs <= 0)
            timerComplete();
    }

    Connections {
        target: root.pluginService
        function onPluginStateChanged(changedPluginId) {
            if (changedPluginId === root.pluginId)
                root.loadHistory();
        }
    }

    PluginGlobalVar {
        id: globalTimer
        varName: "timer"
        defaultValue: Logic.Pomodoro.createTimer("work", root.workDuration)
    }
    Timer {
        objectName: "sessionTimer"
        interval: 1000
        repeat: true
        running: root.timer.running
        onTriggered: {
            globalTimer.set(Logic.Pomodoro.tick(root.timer, Date.now()));
            if (root.timer.mode !== "stopwatch" && root.timer.remainingMs <= 0)
                root.timerComplete();
        }
    }
    function updateDuration(mode, minutes) {
        if (!ready || !globalTimer || !root.timer || root.timer.mode !== mode || mode === "stopwatch")
            return;
        globalTimer.set(Logic.Pomodoro.resize(root.timer, minutes, Date.now()));
        if (root.timer.running && root.timer.remainingMs <= 0)
            timerComplete();
    }

    property bool ownsDND: false
    onAutoSetDNDChanged: {
        if (ready)
            setDND(timer.running);
    }
    Component.onDestruction: setDND(false)
    Connections {
        target: SessionData
        function onDoNotDisturbUntilChanged() {
            if (SessionData.doNotDisturbUntil > 0)
                root.ownsDND = false;
        }
        function onDoNotDisturbChanged() {
            if (!SessionData.doNotDisturb)
                root.ownsDND = false;
        }
    }

    function setDND(running) {
        if (autoSetDND && running && root.isWorkSession) {
            if (!SessionData.doNotDisturb) {
                ownsDND = true;
                SessionData.setDoNotDisturb(true, 0, root.pluginId);
            }
        } else if (ownsDND) {
            ownsDND = false;
            SessionData.setDoNotDisturb(false, 0, root.pluginId);
        }
    }

    function selectMode(mode, autoStart) {
        if (mode === "work")
            mode = root.workMode;
        const current = Logic.Pomodoro.tick(root.timer, Date.now());
        if (Logic.Pomodoro.hasUnrecordedWork(current)) {
            globalTimer.set(current);
            sessionMessageKind = "switchMode";
            return false;
        }
        setDND(false);
        globalTimer.set(Logic.Pomodoro.createTimer(mode, durationForMode(mode)));
        sessionMessageKind = "";
        if (autoStart)
            toggleTimer();
        return true;
    }

    function toggleTimer() {
        globalTimer.set(Logic.Pomodoro.toggle(root.timer, Date.now()));
        if (root.timer.mode !== "stopwatch" && root.timer.remainingMs <= 0) {
            timerComplete();
            return;
        }
        setDND(root.timer.running);
        sessionMessageKind = "";
    }

    function resetTimer() {
        setDND(false);
        globalTimer.set(Logic.Pomodoro.createTimer(root.timer.mode, durationForMode(root.timer.mode)));
        sessionMessageKind = "reset";
    }

    function saveWork() {
        if (!pluginService || !root.isWorkSession)
            return 0;
        loadHistory();
        const now = Date.now();
        const current = Logic.Pomodoro.tick(root.timer, now);
        const result = Logic.Pomodoro.finish(current, history, now, workDuration, root.workMode);
        const nextStats = Logic.Pomodoro.recordSessionStats(sessionStats, current, result.minutes, now);
        setDND(false);
        globalTimer.set(result.timer);
        pluginService.savePluginState(root.pluginId, "sessionStats", nextStats);
        pluginService.savePluginState(root.pluginId, "minutesByDay", result.history);
        return result.minutes;
    }

    function registerSession() {
        if (!pluginService || !root.isWorkSession)
            return I18n.trFor("dankPomodoroTimerPlusPlus", "No work session to record");
        const minutes = saveWork();
        recordedMinutes = minutes;
        sessionMessageKind = minutes > 0 ? "saved" : "tooShort";
        return sessionMessage;
    }

    function timerComplete() {
        if (root.timer.mode === "stopwatch")
            return;
        const wasWork = root.timer.mode === "work";
        if (wasWork) {
            if (!pluginService)
                return;
            saveWork();
        } else {
            setDND(false);
        }
        const command = ["dms", "notify", "--urgency", "normal"];
        if (!playCompletionSound)
            command.push("--hint", "boolean:suppress-sound:true");
        const title = wasWork ? I18n.trFor("dankPomodoroTimerPlusPlus", "Pomodoro complete") : I18n.trFor("dankPomodoroTimerPlusPlus", "Break complete");
        const body = wasWork ? I18n.trFor("dankPomodoroTimerPlusPlus", "Time for a short break.") : I18n.trFor("dankPomodoroTimerPlusPlus", "Ready for another session?");
        Quickshell.execDetached(command.concat([title, body]));
        selectMode(wasWork ? "shortBreak" : "work", wasWork ? autoStartBreaks : autoStartPomodoros);
    }

    IpcHandler {
        objectName: "pomodoroIpc"
        target: "pomodoroTimerPlusPlus"
        function resetTimer(): string {
            root.resetTimer();
            return "POMODORO_TIMER_RESET";
        }
        function toggleTimer(): string {
            root.toggleTimer();
            return root.timer.running ? I18n.trFor("dankPomodoroTimerPlusPlus", "Timer is running") : I18n.trFor("dankPomodoroTimerPlusPlus", "Timer is paused");
        }
        function registerSession(): string {
            return root.registerSession();
        }
        function startWork(): string {
            return root.selectMode("work", true) ? "POMODORO_WORK_STARTED" : root.sessionMessage;
        }
        function startShortBreak(): string {
            return root.selectMode("shortBreak", true) ? "POMODORO_SHORT_BREAK_STARTED" : root.sessionMessage;
        }
        function startLongBreak(): string {
            return root.selectMode("longBreak", true) ? "POMODORO_LONG_BREAK_STARTED" : root.sessionMessage;
        }
    }
}

import QtQuick
import qs.Common
import qs.DCommon.Widgets
import "Pomodoro.js" as Logic

Item {
    id: chart
    property var bars: []
    property color barColor: Theme.primary
    property color labelColor: Theme.surfaceVariantText
    readonly property var weekdays: [I18n.trFor("dankPomodoroTimerPlusPlus", "Sunday"), I18n.trFor("dankPomodoroTimerPlusPlus", "Monday"), I18n.trFor("dankPomodoroTimerPlusPlus", "Tuesday"), I18n.trFor("dankPomodoroTimerPlusPlus", "Wednesday"), I18n.trFor("dankPomodoroTimerPlusPlus", "Thursday"), I18n.trFor("dankPomodoroTimerPlusPlus", "Friday"), I18n.trFor("dankPomodoroTimerPlusPlus", "Saturday")]
    readonly property var months: [I18n.trFor("dankPomodoroTimerPlusPlus", "Jan"), I18n.trFor("dankPomodoroTimerPlusPlus", "Feb"), I18n.trFor("dankPomodoroTimerPlusPlus", "Mar"), I18n.trFor("dankPomodoroTimerPlusPlus", "Apr"), I18n.trFor("dankPomodoroTimerPlusPlus", "May"), I18n.trFor("dankPomodoroTimerPlusPlus", "Jun"), I18n.trFor("dankPomodoroTimerPlusPlus", "Jul"), I18n.trFor("dankPomodoroTimerPlusPlus", "Aug"), I18n.trFor("dankPomodoroTimerPlusPlus", "Sep"), I18n.trFor("dankPomodoroTimerPlusPlus", "Oct"), I18n.trFor("dankPomodoroTimerPlusPlus", "Nov"), I18n.trFor("dankPomodoroTimerPlusPlus", "Dec")]
    readonly property real maximum: Math.max(5, Math.ceil(Logic.Pomodoro.maxMinutes(bars) / 5) * 5)
    readonly property real labelSize: Theme.fontSizeSmall
    readonly property real plotLeft: 4 * labelSize
    readonly property real plotTop: Theme.spacingM
    readonly property real plotWidth: Math.max(1, width - plotLeft - Theme.spacingL)
    readonly property real plotHeight: Math.max(1, height - plotTop - 4 * labelSize - Theme.spacingS)
    property int hoveredIndex: -1
    Accessible.role: Accessible.Chart
    Accessible.name: I18n.trFor("dankPomodoroTimerPlusPlus", "Work minutes by period")

    function labelFor(bar) {
        if (bar.weekdayIndex !== undefined)
            return weekdays[bar.weekdayIndex];
        if (bar.monthIndex >= 0)
            return months[bar.monthIndex];
        return bar.label;
    }

    onBarsChanged: plot.requestPaint()
    onPlotWidthChanged: plot.requestPaint()
    onPlotHeightChanged: plot.requestPaint()
    onBarColorChanged: plot.requestPaint()
    onLabelColorChanged: plot.requestPaint()
    onWeekdaysChanged: plot.requestPaint()
    onMonthsChanged: plot.requestPaint()

    Canvas {
        id: plot
        renderStrategy: Canvas.Cooperative
        anchors.fill: parent
        onPaint: {
            const ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            ctx.font = chart.labelSize + "px sans-serif";
            ctx.textAlign = "right";
            ctx.textBaseline = "middle";
            for (let tick = 0; tick <= 5; tick++) {
                const y = chart.plotTop + chart.plotHeight - tick * chart.plotHeight / 5;
                ctx.strokeStyle = Qt.alpha(chart.labelColor, 0.13);
                ctx.beginPath();
                ctx.moveTo(chart.plotLeft, y);
                ctx.lineTo(chart.plotLeft + chart.plotWidth, y);
                ctx.stroke();
                ctx.fillStyle = chart.labelColor;
                ctx.fillText(String(Math.round(chart.maximum * tick / 5)), chart.plotLeft - Theme.spacingS, y);
            }
            const step = chart.plotWidth / Math.max(1, chart.bars.length);
            const stride = Math.max(1, Math.ceil(chart.bars.length / 9));
            for (let index = 0; index < chart.bars.length; index++) {
                const bar = chart.bars[index];
                const x = chart.plotLeft + index * step;
                const barHeight = bar.minutes / chart.maximum * chart.plotHeight;
                ctx.fillStyle = Qt.alpha(chart.barColor, bar.current ? 1 : 0.8);
                if (bar.minutes > 0)
                    ctx.fillRect(x + Math.min(Theme.spacingXXS, step * 0.12), chart.plotTop + chart.plotHeight - barHeight, Math.max(1, step * 0.76), barHeight);
                if (index % stride === 0 || index === chart.bars.length - 1) {
                    ctx.save();
                    ctx.translate(x + step / 2, chart.plotTop + chart.plotHeight + Theme.spacingM);
                    ctx.rotate(-Math.PI / 5);
                    ctx.fillStyle = chart.labelColor;
                    ctx.textAlign = "right";
                    ctx.fillText(chart.labelFor(bar), 0, 0);
                    ctx.restore();
                }
            }
        }
    }
    MouseArea {
        id: hoverArea
        anchors.fill: parent
        hoverEnabled: true
        onPositionChanged: mouse => {
            const x = mouse.x - chart.plotLeft;
            const y = mouse.y - chart.plotTop;
            const inside = x >= 0 && x < chart.plotWidth && y >= 0 && y <= chart.plotHeight;
            chart.hoveredIndex = inside && chart.bars.length ? Math.floor(x / chart.plotWidth * chart.bars.length) : -1;
        }
        onExited: chart.hoveredIndex = -1
    }
    StyledRect {
        visible: chart.hoveredIndex >= 0 && chart.hoveredIndex < chart.bars.length
        width: tooltip.implicitWidth + 2 * Theme.spacingM
        height: tooltip.implicitHeight + 2 * Theme.spacingS
        x: Math.max(0, Math.min(chart.width - width, hoverArea.mouseX - width / 2))
        y: Math.max(0, hoverArea.mouseY - height - Theme.spacingM)
        color: Theme.surfaceContainerHighest
        radius: Theme.cornerRadiusS
        StyledText {
            id: tooltip
            anchors.centerIn: parent
            text: {
                const bar = chart.bars[chart.hoveredIndex];
                return bar ? I18n.trFor("dankPomodoroTimerPlusPlus", "%1: %2 min").arg(bar.weekdayIndex !== undefined ? chart.labelFor(bar) : bar.key).arg(bar.minutes) : "";
            }
            color: Theme.surfaceText
            font.pixelSize: Theme.fontSizeSmall
        }
    }
}

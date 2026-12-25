import QtQuick
import qs.Common
import qs.DCommon.Widgets
import "Pomodoro.js" as Logic

Row {
    id: chart
    readonly property var monthLabels: [I18n.trFor("dankPomodoroTimerPlusPlus", "Jan"), I18n.trFor("dankPomodoroTimerPlusPlus", "Feb"), I18n.trFor("dankPomodoroTimerPlusPlus", "Mar"), I18n.trFor("dankPomodoroTimerPlusPlus", "Apr"), I18n.trFor("dankPomodoroTimerPlusPlus", "May"), I18n.trFor("dankPomodoroTimerPlusPlus", "Jun"), I18n.trFor("dankPomodoroTimerPlusPlus", "Jul"), I18n.trFor("dankPomodoroTimerPlusPlus", "Aug"), I18n.trFor("dankPomodoroTimerPlusPlus", "Sep"), I18n.trFor("dankPomodoroTimerPlusPlus", "Oct"), I18n.trFor("dankPomodoroTimerPlusPlus", "Nov"), I18n.trFor("dankPomodoroTimerPlusPlus", "Dec")]
    property var bars: []
    readonly property real maximum: Logic.Pomodoro.maxMinutes(bars)
    readonly property real labelHeight: Theme.fontSizeSmall + Theme.spacingS
    height: 4 * labelHeight
    spacing: Theme.spacingXS
    Repeater {
        model: chart.bars
        Item {
            required property var modelData
            width: (chart.width - chart.spacing * Math.max(0, chart.bars.length - 1)) / Math.max(1, chart.bars.length)
            height: chart.height
            Accessible.role: Accessible.StaticText
            Accessible.name: modelData.minutes === 1 ? I18n.trFor("dankPomodoroTimerPlusPlus", "%1: 1 minute").arg(modelData.key) : I18n.trFor("dankPomodoroTimerPlusPlus", "%1: %2 minutes").arg(modelData.key).arg(modelData.minutes)
            StyledText {
                width: parent.width
                text: modelData.minutes > 0 ? modelData.minutes : ""
                color: Theme.surfaceText
                font.pixelSize: Theme.fontSizeSmall
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
            }
            Item {
                width: parent.width
                height: Math.max(0, chart.height - 2 * chart.labelHeight)
                y: chart.labelHeight
                Rectangle {
                    width: parent.width
                    height: Theme.spacingXXS
                    anchors.bottom: parent.bottom
                    color: Qt.alpha(Theme.primary, 0.15)
                }
                Rectangle {
                    width: parent.width
                    height: modelData.minutes > 0 ? Math.min(parent.height, Math.max(Theme.spacingXS, modelData.minutes / chart.maximum * parent.height)) : 0
                    anchors.bottom: parent.bottom
                    radius: Theme.cornerRadiusXS
                    color: Qt.alpha(Theme.primary, modelData.current ? 1 : 0.55)
                }
            }
            StyledText {
                width: parent.width
                anchors.bottom: parent.bottom
                text: modelData.monthIndex >= 0 ? chart.monthLabels[modelData.monthIndex] : modelData.label
                color: modelData.current ? Theme.primary : Theme.surfaceVariantText
                font.pixelSize: Theme.fontSizeSmall
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
            }
        }
    }
}

pragma Singleton
import QtQuick
QtObject {
    readonly property color primary: "#b6c4ff"
    readonly property color secondary: "#ed9bc6"
    readonly property color info: "#89d6d2"
    readonly property color warning: "#efc080"
    readonly property color success: "#4caf50"
    readonly property color error: "#f2b8b5"
    readonly property color surface: "#17181d"
    readonly property color surfaceText: "#eeeeee"
    readonly property color surfaceVariantText: "#aaaaaa"
    readonly property color widgetTextColor: "#eeeeee"
    readonly property color surfaceContainerHigh: "#242630"
    readonly property color surfaceContainerHighest: "#333640"
    readonly property color widgetIconColor: "#008877"
    readonly property int spacingXL: 24
    readonly property int iconSizeSmall: 16
    readonly property int iconSizeLarge: 32
    readonly property int spacingXXS: 2
    readonly property int iconSizeMedium: 20
    readonly property int cornerRadiusS: 8
    readonly property int cornerRadiusXS: 4
    readonly property int spacingXS: 4
    readonly property int spacingS: 8
    readonly property int spacingM: 12
    readonly property int spacingL: 16
    readonly property int cornerRadius: 12
    readonly property int fontSizeSmall: 12
    readonly property int fontSizeMedium: 14
    readonly property int fontSizeLarge: 18
    readonly property int fontSizeXLarge: 20
    readonly property int fontSizeXXLarge: 28
    readonly property int fontSizeDisplay: 36
    readonly property int iconSize: 24
    function barIconSize() { return 24; }
    function barTextSize() { return 14; }
    function hairline() { return 1; }
}

import QtQuick
import qs.Common
import qs.DCommon.Widgets

DButton {
    property int controlSize: 2 * Theme.iconSizeLarge
    width: controlSize
    buttonHeight: controlSize
    minimumWidth: 0
    maximumWidth: width
    iconSize: Theme.iconSize
    textColor: Theme.surfaceText
    variant: "text"
    Accessible.name: tooltipText
}

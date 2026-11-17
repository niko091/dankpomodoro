pragma Singleton
import QtQuick
QtObject {
    property bool doNotDisturb: false
    property double doNotDisturbUntil: 0
    function setDoNotDisturb(value, minutes, origin) {
        doNotDisturb = value;
        doNotDisturbUntil = value && minutes > 0 ? Date.now() + minutes * 60000 : 0;
    }
}

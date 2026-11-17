pragma Singleton
import QtQuick
QtObject {
    function getPluginSettingsForPlugin(pid) { return PluginService.settings[pid] ?? {}; }
}

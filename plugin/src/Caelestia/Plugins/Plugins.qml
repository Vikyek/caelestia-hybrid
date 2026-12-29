pragma Singleton

import Caelestia.Plugins

PluginsBase {
    readonly property bool installing: false
    readonly property string installingPlugin: ""
    property string installError: ""
    property string removeError: ""

    function entryPoints(type: int): list<pluginEntryPoint> {
        entryPointsRevision; // For reactivity
        return __entryPoints(type);
    }

    function installPlugin(repo: string, path: string, id: string): void {
        installError = qsTr("Plugin installation is not implemented in this build");
        console.warn("Plugins.installPlugin: not implemented in this build");
    }

    function cancelInstall(): void {
        console.warn("Plugins.cancelInstall: not implemented in this build");
    }

    function isManaged(id: string): bool {
        return false;
    }

    function removePlugin(id: string): bool {
        removeError = qsTr("Plugin removal is not implemented in this build");
        console.warn("Plugins.removePlugin: not implemented in this build");
        return false;
    }
}

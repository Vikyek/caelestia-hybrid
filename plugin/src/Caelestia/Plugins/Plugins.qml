pragma Singleton

import Caelestia.Plugins

PluginsBase {
    readonly property bool installing: false
    readonly property string installingPlugin: ""
    readonly property string installError: ""
    readonly property string removeError: ""

    function entryPoints(type: int): list<pluginEntryPoint> {
        entryPointsRevision; // For reactivity
        return __entryPoints(type);
    }

    function installPlugin(repo: string, path: string, id: string): void {}
    function cancelInstall(): void {}
    function isManaged(id: string): bool { return false; }
    function removePlugin(id: string): bool { return false; }
}

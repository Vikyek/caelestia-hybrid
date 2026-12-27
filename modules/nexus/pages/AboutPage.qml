import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import Caelestia
import Caelestia.Config
import qs.components
import qs.services
import qs.utils
import qs.modules.nexus.common

PageBase {
    id: root

    // Plugin support is not wired up yet; always 0 for now
    readonly property int pluginCount: 0

    property string quickshellVersion
    property string cliVersion
    property string boardModel

    readonly property string deviceName: {
        if (SysInfo.boardName || !root.boardModel)
            return SysInfo.device;
        if (!SysInfo.boardVendor || root.boardModel.toLowerCase().startsWith(SysInfo.boardVendor.toLowerCase()))
            return root.boardModel;
        return `${SysInfo.boardVendor} ${root.boardModel}`;
    }

    title: qsTr("About")

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        // e.g. "Quickshell 0.3.0 (revision ...)"
        Process {
            running: true
            command: ["quickshell", "--version"]
            stdout: StdioCollector {
                onStreamFinished: root.quickshellVersion = text.trim().split(" ")[1] ?? ""
            }
        }

        // Parsed from the caelestia CLI's package listing; the sh wrapper avoids a
        // warning when the (optional) CLI isn't installed
        Process {
            running: true
            command: ["sh", "-c", "command -v caelestia >/dev/null 2>&1 && caelestia --version 2>/dev/null || echo __MISSING__"]
            stdout: StdioCollector {
                onStreamFinished: {
                    if (text.includes("__MISSING__")) {
                        root.cliVersion = qsTr("Not installed");
                        return;
                    }
                    const m = text.match(/(?:caelestia(?:-hybrid)?-cli|midnight-cli)\S*\s+(?!not\b)(\S+)/);
                    if (m)
                        root.cliVersion = m[1];
                    else
                        root.cliVersion = text.trim() ? qsTr("Installed") : qsTr("Not installed");
                }
            }
        }

        FileView {
            path: "/sys/class/dmi/id/board_name"
            printErrors: false
            onLoaded: root.boardModel = SysInfo.sanitiseDmi(text())
        }

        // Hero
        ConnectedRect {
            Layout.fillWidth: true
            first: true
            last: true
            implicitHeight: hero.implicitHeight + Tokens.padding.extraLarge * 2

            ColumnLayout {
                id: hero

                property int clicks: 0

                anchors.centerIn: parent
                width: parent.width - Tokens.padding.largeIncreased * 2
                spacing: Tokens.spacing.small

                AnimatedLogo {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.preferredWidth: implicitWidth
                    Layout.preferredHeight: implicitHeight
                }

                StyledText {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.topMargin: Tokens.spacing.small
                    text: "Caelestia Hybrid"
                    font: Tokens.font.headline.builders.large.width(110).build()
                }

                StyledText {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.topMargin: Tokens.spacing.small
                    text: qsTr("MiDnight + OP-Caelestia • Unified Shell")
                    color: Colours.palette.m3onSurfaceVariant
                    font: Tokens.font.label.medium
                    opacity: 0.8
                }

                StyledText {
                    Layout.alignment: Qt.AlignHCenter
                    text: CUtils.version ? `v${CUtils.version}` : "…"
                    color: Colours.palette.m3onSurfaceVariant
                    font: Tokens.font.body.medium

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            if (GlobalConfig.general.developerMode) {
                                Toaster.toast(qsTr("Developer Options"), qsTr("No need, you are already a developer."), "construction");
                                return;
                            }

                            hero.clicks++;
                            const remaining = 7 - hero.clicks;
                            if (remaining > 0 && remaining <= 4) {
                                Toaster.toast(qsTr("Developer Options"), qsTr("You are now %1 steps away from being a developer.").arg(remaining), "construction");
                            } else if (remaining === 0) {
                                root.nState.justUnlockedDevMode = true;
                                GlobalConfig.general.developerMode = true;
                                Toaster.toast(qsTr("Developer Options"), qsTr("You are now a developer!"), "construction");
                            }
                        }
                    }
                }
            }
        }

        // System
        SectionHeader {
            text: qsTr("System")
        }

        InfoRow {
            first: true
            label: qsTr("Hostname")
            value: SysInfo.hostname
        }

        InfoRow {
            label: qsTr("Device")
            value: root.deviceName
        }

        InfoRow {
            label: qsTr("Distro")
            value: SysInfo.osPrettyName || SysInfo.osName
        }

        InfoRow {
            label: qsTr("Kernel")
            value: SysInfo.kernel
        }

        InfoRow {
            last: true
            label: qsTr("Firmware")
            value: SysInfo.firmware
        }

        // Software
        SectionHeader {
            text: qsTr("Software")
        }

        InfoRow {
            first: true
            label: qsTr("Shell")
            value: CUtils.version || "…"
        }

        InfoRow {
            label: qsTr("CLI")
            value: root.cliVersion || "…"
        }

        InfoRow {
            label: qsTr("Quickshell")
            value: root.quickshellVersion || "…"
        }

        InfoRow {
            last: true
            label: qsTr("Qt")
            value: CUtils.qtVersion || "…"
        }

        // Plugins
        SectionHeader {
            text: qsTr("Plugins")
        }

        InfoRow {
            first: true
            last: true
            label: qsTr("Loaded plugins")
            value: root.pluginCount.toString()
        }
    }
}

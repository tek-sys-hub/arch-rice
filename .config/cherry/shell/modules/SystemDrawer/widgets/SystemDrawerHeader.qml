import QtQuick
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects
import Quickshell
import Quickshell.Io
import qs.core
import qs.services

Item {
    id: root
    property real uiScale: 1.0
    property string githubUsername: "tek-sys-hub"
    signal openSettingsRequested()

    implicitWidth: col.implicitWidth
    implicitHeight: col.implicitHeight

    property string displayName: githubUsername
    property string avatarUrl: `https://avatars.githubusercontent.com/${githubUsername}`
    property string bio: ""
    property int publicRepos: 0
    property int followers: 0
    property int following: 0
    property bool profileLoaded: false

    property Process _profileProc: Process {
        running: false
        command: ["gh", "api", `users/${root.githubUsername}`]

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const data = JSON.parse(text);
                    if (data && data.login) {
                        root.displayName = data.name || data.login;
                        root.avatarUrl = data.avatar_url || root.avatarUrl;
                        root.bio = data.bio || "";
                        root.publicRepos = data.public_repos ?? 0;
                        root.followers = data.followers ?? 0;
                        root.following = data.following ?? 0;
                        root.profileLoaded = true;
                    }
                } catch (e) {}
            }
        }

        onExited: code => {
            if (code !== 0 && !root.profileLoaded)
                root._fetchProfileHttp();
        }
    }

    function _fetchProfileHttp() {
        const xhr = new XMLHttpRequest();
        xhr.open("GET", `https://api.github.com/users/${root.githubUsername}`);
        xhr.timeout = 8000;
        xhr.onreadystatechange = function () {
            if (xhr.readyState !== XMLHttpRequest.DONE || xhr.status !== 200)
                return;
            try {
                const data = JSON.parse(xhr.responseText);
                if (data && data.login) {
                    root.displayName = data.name || data.login;
                    root.avatarUrl = data.avatar_url || root.avatarUrl;
                    root.bio = data.bio || "";
                    root.publicRepos = data.public_repos ?? 0;
                    root.followers = data.followers ?? 0;
                    root.following = data.following ?? 0;
                    root.profileLoaded = true;
                }
            } catch (e) {}
        };
        xhr.send();
    }

    Component.onCompleted: _profileProc.running = true

    ColumnLayout {
        id: col
        width: parent.width
        anchors.verticalCenter: parent.verticalCenter
        spacing: 10 * root.uiScale

        // ── GitHub Profile row ────────────────────────────────────
        RowLayout {
            Layout.fillWidth: true
            spacing: 14 * root.uiScale

            Item {
                width: 56 * root.uiScale
                height: 56 * root.uiScale

                Image {
                    id: avatarImage
                    anchors.fill: parent
                    fillMode: Image.PreserveAspectCrop
                    source: root.avatarUrl
                    asynchronous: false
                    cache: true
                    visible: false
                    sourceSize.width: width * 2
                    sourceSize.height: height * 2
                }
                Rectangle {
                    id: avatarCircleMask
                    anchors.fill: parent
                    color: "black"
                    radius: width / 2
                    visible: false
                }
                OpacityMask {
                    anchors.fill: parent
                    maskSource: avatarCircleMask
                    source: avatarImage
                    visible: avatarImage.status === Image.Ready
                }
                Rectangle {
                    anchors.fill: parent
                    border.color: Theme.selected
                    border.width: 2
                    color: "transparent"
                    radius: width / 2
                    visible: avatarImage.status === Image.Ready
                }
                Rectangle {
                    anchors.fill: parent
                    border.color: Theme.borderColor
                    border.width: 2
                    color: Theme.backgroundAlt
                    radius: width / 2
                    visible: avatarImage.status !== Image.Ready

                    LucideIcon {
                        anchors.centerIn: parent
                        icon: "git-branch"
                        size: 26 * root.uiScale
                        color: Theme.selected
                    }
                }
            }

            // GitHub Name + PC user + @handle + repos/followers
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2 * root.uiScale
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6 * root.uiScale
                    Text {
                        text: root.displayName
                        color: ghNameHover.hovered ? Theme.selected : Theme.foreground
                        font.family: Theme.fontName
                        font.pixelSize: 16 * root.uiScale
                        font.bold: true
                        elide: Text.ElideRight
                        Layout.maximumWidth: 165 * root.uiScale
                    }
                    Text {
                        text: `• ${SystemInfo.username}`
                        color: Theme.selected
                        font.family: Theme.fontName
                        font.pixelSize: 12 * root.uiScale
                        font.bold: true
                        opacity: 0.9
                    }
                }
                Text {
                    Layout.fillWidth: true
                    text: root.profileLoaded
                        ? `@${root.githubUsername} • ${root.publicRepos} repos • ${root.followers} followers`
                        : `@${root.githubUsername}`
                    color: Theme.foreground
                    font.family: Theme.fontName
                    font.pixelSize: 11 * root.uiScale
                    opacity: 0.68
                    elide: Text.ElideRight
                }

                HoverHandler {
                    id: ghNameHover
                    cursorShape: Qt.PointingHandCursor
                }
                TapHandler {
                    onTapped: Quickshell.execDetached(["xdg-open", `https://github.com/${root.githubUsername}`])
                }
            }

            RowLayout {
                spacing: 10 * root.uiScale
                Layout.alignment: Qt.AlignRight | Qt.AlignVCenter

                IconButton {
                    icon: "settings"
                    size: 32 * root.uiScale
                    iconSize: 16 * root.uiScale
                    radius: Theme.radius
                    hoverColor: Theme.selected
                    activeColor: Theme.color2
                    normalColor: Theme.backgroundAlt
                    idleOpacity: 0.4
                    tooltipText: "Open Settings Menu"
                    onTapped: root.openSettingsRequested()
                }

                IconButton {
                    icon: "power"
                    size: 32 * root.uiScale
                    iconSize: 16 * root.uiScale
                    radius: Theme.radius
                    hoverColor: Theme.color1
                    activeColor: Theme.color1
                    normalColor: Theme.backgroundAlt
                    idleOpacity: 0.4
                    tooltipText: "Open Power Menu"
                    onTapped: ShellState.powerMenuOpened = true
                }
            }
        }

        // ── OS info strip (right under top profile & buttons) ─────
        Rectangle {
            Layout.fillWidth: true
            height: 30 * root.uiScale
            radius: Theme.radius
            color: Theme.backgroundAlt

            RowLayout {
                anchors {
                    fill: parent
                    leftMargin: 12 * root.uiScale
                    rightMargin: 12 * root.uiScale
                }
                spacing: 8 * root.uiScale
                LucideIcon {
                    icon: "box"
                    size: 18 * root.uiScale
                    color: Theme.selected
                }
                Text {
                    text: SystemInfo.osName
                    color: Theme.foreground
                    font.family: Theme.fontName
                    font.pixelSize: 12 * root.uiScale
                    opacity: 0.85
                }
                Rectangle {
                    width: 1
                    height: 10 * root.uiScale
                    color: Theme.borderColor
                    opacity: 0.5
                }
                LucideIcon {
                    icon: "layout-dashboard"
                    size: 18 * root.uiScale
                    color: Theme.selected
                }
                Text {
                    text: SystemInfo.windowManager
                    color: Theme.foreground
                    font.family: Theme.fontName
                    font.pixelSize: 12 * root.uiScale
                    opacity: 0.85
                }
            }
        }

        // ── GitHub Bio ────────────────────────────────────────────
        Text {
            visible: root.bio !== ""
            Layout.fillWidth: true
            text: root.bio
            color: Theme.foregroundAlt
            font.family: Theme.fontName
            font.pixelSize: 11 * root.uiScale
            opacity: 0.78
            wrapMode: Text.Wrap
            maximumLineCount: 2
            elide: Text.ElideRight
        }

        // ── GitHub Contributions Graph (grouped with profile) ─────
        GitHubContributionsCard {
            Layout.fillWidth: true
            uiScale: root.uiScale
            username: root.githubUsername
            fullWidth: true
        }
    }
}

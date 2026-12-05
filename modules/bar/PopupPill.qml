import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire
import "../../services"
import "../../"

Rectangle {
    id: root

    readonly property int networkExpandedWidth: 500
    readonly property int audioExpandedWidth: 300
    readonly property int collapsedWidth: iconRow.implicitWidth + Config.pillPadding
    readonly property int networkExpandedHeight: 400
    readonly property int audioExpandedHeight: 400
    readonly property int collapsedHeight: Config.barHeight

    implicitWidth: networkExpanded ? networkExpandedWidth : audioExpanded ? audioExpandedWidth : collapsedWidth

    implicitHeight: networkExpanded ? networkExpandedHeight : audioExpanded ? audioExpandedHeight : collapsedHeight
    radius: Config.barHeight / 2
    color: ThemeService.mdSurface
    clip: true

    Behavior on implicitWidth {
        NumberAnimation {
            duration: Config.animSlow
            easing.type: Config.easeEnter
        }
    }
    Behavior on implicitHeight {
        NumberAnimation {
            duration: Config.animSlow
            easing.type: Config.easeEnter
        }
    }
    Behavior on radius {
        NumberAnimation {
            duration: Config.animSlow
            easing.type: Config.easeEnter
        }
    }
    Behavior on color {
        ColorAnimation {
            duration: Config.animNormal
            easing.type: Config.easeEnter
        }
    }

    property bool audioExpanded: false
    property bool networkExpanded: false

    Item {
        id: idleState
        anchors.fill: parent
        opacity: audioExpanded || networkExpanded ? 0 : 1
        scale: opacity
        visible: opacity > 0

        Behavior on scale {
            NumberAnimation {
                duration: Config.animSlow
                easing.type: Easing.OutBack
                easing.overshoot: 0.5
            }
        }

        Behavior on opacity {
            NumberAnimation {
                duration: Config.animVeryFast
                easing.type: Config.easeEnter
            }
        }

        RowLayout {
            id: iconRow
            anchors.centerIn: parent
            spacing: Config.space200

            Text {
                id: networkIcon
                text: "\udb82\udd25" // fa-wifi
                font {
                    pixelSize: Config.typeXl + 2
                }
                color: networkHover.hovered ? Qt.tint(ThemeService.mdPrimary, Qt.alpha(ThemeService.mdOnPrimary, 0.10)) : ThemeService.mdPrimary
                scale: networkTap.pressed ? 1 : (networkHover.hovered ? 1.06 : 1.0)

                HoverHandler {
                    id: networkHover
                    cursorShape: Qt.PointingHandCursor
                }
                TapHandler {
                    id: networkTap
                    onTapped: networkExpanded = !networkExpanded
                }

                Behavior on scale {
                    NumberAnimation {
                        duration: Config.animNormal
                        easing.type: Config.easeEnter
                    }
                }
                Behavior on color {
                    ColorAnimation {
                        duration: Config.animNormal
                        easing.type: Config.easeEnter
                    }
                }
            }

            Text {
                id: audioIcon
                text: "\udb81\udd7e" // fa-bell
                font {
                    pixelSize: Config.typeXl + 5
                }
                color: audioHover.hovered ? Qt.tint(ThemeService.mdPrimary, Qt.alpha(ThemeService.mdOnPrimary, 0.10)) : ThemeService.mdPrimary
                scale: audioTap.pressed ? 1 : (audioHover.hovered ? 1.06 : 1.0)

                HoverHandler {
                    id: audioHover
                    cursorShape: Qt.PointingHandCursor
                }
                TapHandler {
                    id: audioTap
                    onTapped: audioExpanded = !audioExpanded
                }

                Behavior on scale {
                    NumberAnimation {
                        duration: Config.animNormal
                        easing.type: Config.easeEnter
                    }
                }
                Behavior on color {
                    ColorAnimation {
                        duration: Config.animNormal
                        easing.type: Config.easeEnter
                    }
                }
            }
        }
    }
    // i need to modularise this and put it on a loader in the future
    Item {
        id: audioState

        readonly property bool outputMuted: Pipewire.defaultAudioSink?.audio?.muted ?? false
        readonly property real volume: Pipewire.defaultAudioSink?.audio?.volume ?? 0.0

        PwObjectTracker {
            objects: [Pipewire.defaultAudioSink]
        }

        anchors.fill: parent
        anchors.margins: Config.space200
        opacity: audioExpanded && !networkExpanded ? 1 : 0
        visible: opacity > 0
        // scale: opacity

        Behavior on scale {
            NumberAnimation {
                duration: Config.animSlow
                easing.type: Easing.OutBack
                easing.overshoot: 0.5
            }
        }

        Behavior on opacity {
            NumberAnimation {
                duration: Config.animVeryFast
                easing.type: Config.easeEnter
            }
        }

        ColumnLayout {
            id: audioColumn
            anchors.fill: parent
            spacing: Config.space150

            Rectangle {
                id: outputCard
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignTop
                implicitHeight: outputColumn.implicitHeight + Config.space150
                border {
                    width: 1
                    color: ThemeService.mdSubtleOutlineVariant
                }
                radius: Config.radiusLg
                color: ThemeService.mdSurfaceContainer
                // clip: true

                ColumnLayout {
                    id: outputColumn
                    anchors.fill: parent
                    anchors.margins: Config.space150
                    spacing: Config.space150

                    RowLayout {
                        Layout.fillWidth: true
                        // Layout.fillHeight: true
                        spacing: Config.space150

                        Rectangle {
                            id: muteButton
                            Layout.preferredWidth: 40
                            Layout.preferredHeight: Layout.preferredWidth
                            // going to switch to error coloring but i need to clean this up
                            color: muteButtonPressed.pressed ? Qt.tint(ThemeService.mdSurfaceContainerHighest, Qt.alpha(ThemeService.mdPrimary, 0.10)) : muteButtonHovered.hovered ? Qt.tint(ThemeService.mdSurfaceContainerHighest, Qt.alpha(ThemeService.mdPrimary, 0.08)) : ThemeService.mdSurfaceContainerHighest
                            radius: Config.radiusMd
                            scale: muteButtonPressed.pressed ? 0.96 : 1.0

                            Behavior on scale {
                                NumberAnimation {
                                    duration: Config.animFast
                                    easing.type: Config.easeEnter
                                }
                            }
                            Behavior on color {
                                ColorAnimation {
                                    duration: Config.animNormal
                                    easing.type: Config.easeEnter
                                }
                            }
                            HoverHandler {
                                id: muteButtonHovered
                            }
                            TapHandler {
                                id: muteButtonPressed
                                onTapped: {
                                    if (Pipewire.defaultAudioSink?.audio) {
                                        Pipewire.defaultAudioSink.audio.muted = !Pipewire.defaultAudioSink.audio.muted;
                                    }
                                }
                            }

                            Text {
                                id: notiIcon
                                anchors.centerIn: parent
                                text: audioState.outputMuted ? "\udb81\udd81" : "\udb81\udd7e"
                                font {
                                    pixelSize: Config.type2xl
                                }
                                color: ThemeService.mdPrimary
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.alignment: Qt.AlignVCenter
                            spacing: Config.space50

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: Config.space150

                                Text {
                                    text: "Output"
                                    color: ThemeService.mdOnSurface

                                    font {
                                        family: Config.fontFamily2
                                        pixelSize: Config.typeLg
                                        weight: 500
                                    }
                                }

                                Item {
                                    Layout.fillWidth: true
                                }

                                Text {
                                    text: Math.round(audioState.volume * 100) + "%"
                                    color: ThemeService.mdOnSurface

                                    font {
                                        family: Config.fontFamily2
                                        pixelSize: Config.typeLg
                                        weight: 500
                                    }
                                }
                                Rectangle {
                                    id: expandButton
                                    Layout.preferredWidth: 25
                                    Layout.preferredHeight: Layout.preferredWidth
                                    color: chevronPress.pressed ? Qt.alpha(ThemeService.mdPrimary, 0.10) : (chevronHover.hovered ? Qt.alpha(ThemeService.mdPrimary, 0.08) : "transparent")

                                    radius: Config.radiusLg
                                    scale: muteButtonPressed.pressed ? 0.96 : 1.0

                                    Behavior on scale {
                                        NumberAnimation {
                                            duration: Config.animFast
                                            easing.type: Config.easeEnter
                                        }
                                    }
                                    Behavior on color {
                                        ColorAnimation {
                                            duration: Config.animNormal
                                            easing.type: Config.easeEnter
                                        }
                                    }

                                    HoverHandler {
                                        id: chevronHover
                                    }
                                    TapHandler {
                                        id: chevronPress
                                    }

                                    Text {
                                        text: "\uf078"
                                        font.pixelSize: Config.typeLg
                                        font.family: Config.fontFamily2
                                        color: ThemeService.mdPrimary
                                        rotation: root.expanded ? 180 : 0

                                        anchors.centerIn: parent
                                        Behavior on rotation {
                                            NumberAnimation {
                                                duration: Config.animSlow
                                                easing.type: Config.easeEnter
                                            }
                                        }
                                    }
                                }
                            }

                            Text {
                                Layout.fillWidth: true
                                text: Pipewire.defaultAudioSink?.description ?? "No output device"
                                color: ThemeService.mdOnSurfaceVariant

                                font {
                                    family: Config.fontFamily2
                                    pixelSize: Config.typeMd
                                }
                                elide: Text.ElideRight
                            }
                        }
                    }

                    Slider {
                        id: outputSlider
                        Layout.fillWidth: true
                        implicitHeight: 26

                        value: audioState.volume
                        from: 0.0
                        to: 1.5

                        onMoved: {
                            if (Pipewire.defaultAudioSink?.audio) {
                                Pipewire.defaultAudioSink.audio.volume = value;
                            }
                        }

                        background: Rectangle {
                            x: outputSlider.leftPadding
                            y: outputSlider.topPadding
                            width: outputSlider.availableWidth
                            height: outputSlider.availableHeight
                            radius: Config.radiusSm
                            color: ThemeService.mdSurfaceContainerHighest

                            Rectangle {
                                width: outputSlider.visualPosition * parent.width
                                height: parent.height
                                radius: parent.radius
                                color: ThemeService.mdPrimary
                            }
                        }

                        handle: null
                    }
                    Item {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                    }
                }
            }

            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true
            }
        }
    }
}

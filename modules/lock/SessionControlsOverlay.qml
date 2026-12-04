// modules/lock/SessionControlsOverlay.qml — v2.2.1 (correções 4C).
//
// CORRECOES v2.2.1 (Fase 4C):
//   1. Geometria da v1 restaurada dentro do panelWrapper:
//      panelBg = StyledRect escuro ancorado a panelWrapper com
//      anchors.right: panelWrapper.right e anchors.rightMargin:
//      -Tokens.rounding.extraLarge (bi-painel: o fundo estica ate a borda
//      direita, arredondado so na esquerda). A coluna (menu) com
//      anchors.right: panelWrapper.right, anchors.rightMargin:
//      Tokens.padding.large, anchors.verticalCenter: panelWrapper
//      .verticalCenter (folga Tokens.padding.large dos dois lados, como a v1).
//      panelWrapper tem a borda direita coincidindo com a borda direita da
//      raiz quando aberto (offsetScale = 0).
//   2. Parametros formais: onPressed/onPositionChanged/onClicked/onReleased
//      usam (mouse) => { ... } — em vez de "Parameter mouse is not
//      declared" sobre as linhas 78, 83, 105, 112.
//   3. edgeStrip: dragging zerado em onReleased, onCanceled e em
//      onEnabledChanged (quando o menu abre e a faixa sai do ar).
//   4. dryRun: true na raiz e no componente SessionButton. Zero numeros
//      literais novos fora de 0/1/2. Imports iguais ao menu real.
//
// Imports: QtQuick, QtQuick.Layouts, Quickshell, Caelestia.Config,
//   Caelestia.Services, qs.components.effects (ColouredIcon),
//   qs.components (AnimatedImage, IconButton, StyledRect),
//   qs.components.controls, qs.services, qs.utils.

import QtQuick
import QtQuick.Layouts
import Quickshell
import Caelestia.Config
import Caelestia.Services
import qs.components.effects
import qs.components
import qs.components.controls
import qs.services
import qs.utils

Item {
    id: root
    property bool open: false
    property bool dryRun: true
    property alias dragging: edgeStrip.dragging

    // 0. Raiz SEMPRE visivel (correcao v2.2): edgeStrip e outside recebem
    //    mouse mesmo com o menu fechado.
    width: parent.width
    height: parent.height
    focus: false
    z: 2

    Shortcut {
        sequence: "Meta+Alt+C"
        onActivated: root.open = !root.open
    }

    Shortcut {
        sequence: "Escape"
        enabled: root.open
        onActivated: root.open = false
    }

    // 3a. edgeStrip: faixa na borda direita (Config.border.minThickness = 2px),
    //     só ativa quando o menu está fechado. Parametros formais mouse.x/mouse.y.
    MouseArea {
        id: edgeStrip
        anchors { right: parent.right; top: parent.top; bottom: parent.bottom }
        width: Config.border.minThickness
        enabled: !root.open
        hoverEnabled: false
        acceptedButtons: Qt.LeftButton
        property bool dragging: false
        property real dragStartX: 0

        onPressed: (mouse) => {
            dragStartX = mouse.x
            dragging = true
        }

        onPositionChanged: (mouse) => {
            if (!dragging) return
            const dx = mouse.x - dragStartX
            const top = panelBg.mapToItem(edgeStrip, 0, 0).y
            if (mouse.y >= top - Config.border.rounding
                && mouse.y <= top + panelBg.height + Config.border.rounding
                && dx < -Config.session.dragThreshold) {
                root.open = true
                dragStartX = mouse.x
            }
        }

        onClicked: (mouse) => { root.open = false }

        onReleased: (mouse) => { dragging = false }

        onCanceled: (mouse) => { dragging = false }

        onEnabledChanged: { if (!enabled) dragging = false }
    }

    // 3b. outside: área total, só ativa quando o menu está aberto.
    MouseArea {
        id: outside
        anchors.fill: parent
        hoverEnabled: false
        enabled: root.open
        property real dragStartX: 0

        onPressed: (mouse) => { dragStartX = mouse.x }

        onClicked: (mouse) => {
            const p = outside.mapToItem(panelBg, mouse.x, mouse.y)
            if (!panelBg.contains(p)) root.open = false
        }

        onPositionChanged: (mouse) => {
            if (mouse.x - dragStartX > Config.session.dragThreshold) {
                root.open = false
            }
        }
    }

    // 4. panelWrapper: fundo escuro + coluna de botões (o SOMENTE que
    //    desliza). visible/opacity/offsetScale/margem = padrão Wrapper
    //    real, aplicado no container do fundo+botões.
    Item {
        id: panelWrapper
        property real offsetScale: root.open ? 0 : 1
        property real sidebarOffset: 0
        visible: offsetScale < 1
        opacity: 1 - offsetScale
        Behavior on offsetScale { Anim {} }
        anchors { right: parent.right; verticalCenter: parent.verticalCenter }
        anchors.rightMargin: -(panelBg.implicitWidth + 5 + sidebarOffset) * offsetScale

        StyledRect {
            id: panelBg
            color: Colours.tPalette.m3surface
            radius: Tokens.rounding.extraLarge
            // 1. Geometria da v1: fundo ancorado a panelWrapper, com margem
            //    de Tokens.rounding.extraLarge na borda direita.
            anchors { right: panelWrapper.right; verticalCenter: panelWrapper.verticalCenter }
            anchors.rightMargin: -Tokens.rounding.extraLarge
            implicitWidth: menu.implicitWidth + Tokens.padding.large * 2 + Tokens.rounding.extraLarge
            implicitHeight: menu.implicitHeight + Tokens.padding.large * 2
        }

        // 1. Geometria da v1: coluna ancorada a panelWrapper, com
        //    Tokens.padding.large nos dois lados.
        Column {
                id: menu
                anchors { right: panelWrapper.right; verticalCenter: panelWrapper.verticalCenter }
                anchors.rightMargin: Tokens.padding.large
                spacing: Tokens.spacing.large

                SessionButton { id: shutdown; icon: Config.session.icons.shutdown; command: Config.session.commands.shutdown; dryRun: root.dryRun }
                Loader {
                    active: Config.paths.sessionGif.trim() !== ""
                    sourceComponent: AnimatedImage {
                        width: Tokens.sizes.session.button
                        height: Tokens.sizes.session.button
                        sourceSize.width: width * ((QsWindow.window as QsWindow)?.devicePixelRatio ?? 1)
                        playing: visible
                        asynchronous: true
                        speed: Config.general.sessionGifSpeed
                        source: Paths.absolutePath(Config.paths.sessionGif)
                        fillMode: AnimatedImage.PreserveAspectFit
                    }
                }
                SessionButton { id: hibernate; icon: Config.session.icons.hibernate; command: Config.session.commands.hibernate; dryRun: root.dryRun }
                SessionButton {
                    id: gamescope
                    icon: ""
                    command: ["/home/home/.local/bin/enter-gamescope"]
                    dryRun: root.dryRun
                    ColouredIcon {
                        anchors.centerIn: parent
                        implicitSize: Tokens.sizes.session.button * 0.48
                        source: "file://" + Paths.home + "/.config/caelestia/assets/steam.svg"
                        colour: gamescope.hovered ? Colours.palette.m3onPrimary : Colours.palette.m3onSurface
                    }
                }
                SessionButton { id: reboot; icon: Config.session.icons.reboot; command: Config.session.commands.reboot; dryRun: root.dryRun }

                // Componente botão (idêntico à v1: dryRun true por padrão).
                component SessionButton: IconButton {
                    id: button
                    required property list<string> command
                    property bool dryRun: true
                    function exec(): void {
                        if (dryRun) {
                            Quickshell.execDetached(["notify-send", "DRY-RUN", command.join(" ")])
                        } else {
                            if (!SessionManager.exec(command)) {
                                Quickshell.execDetached(command)
                            }
                        }
                    }
                    implicitWidth: Tokens.sizes.session.button
                    implicitHeight: Tokens.sizes.session.button
                    inactiveColour: activeFocus ? Colours.palette.m3secondaryContainer : Colours.tPalette.m3surfaceContainer
                    inactiveOnColour: activeFocus ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurface
                    radius: pressed ? Tokens.rounding.medium : activeFocus ? Tokens.rounding.extraLarge : Tokens.rounding.largeIncreased
                    font: Tokens.font.icon.builders.large.scale(1.3).build()
                    onClicked: exec()
                    focus: false
                }
            }
        }
    }

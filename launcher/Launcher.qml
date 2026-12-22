import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import qs
import "utils" as Utils

Scope {
    id: launcher

    property bool opened: false
    property int currentIndex: 0

    readonly property int rowHeight: 38
    readonly property string query: input.text.trim()
    readonly property string mode: query.startsWith("=") ? "calc" : query.startsWith(":") ? "emoji" : "apps"

    readonly property var resultItems: {
        if (!opened)
            return [];
        if (mode === "calc")
            return [utils.calculate(query.slice(1))];
        if (mode === "emoji")
            return utils.searchEmoji(query.slice(1));

        // Pass the raw input so a space is distinct from an empty field.
        return utils.search(input.text);
    }

    readonly property bool hasResults: resultItems.length > 0

    onResultItemsChanged: {
        currentIndex = 0;
        Qt.callLater(launcher.resetScroll);
    }

    function resetScroll(): void {
        results.cancelFlick();
        results.positionViewAtIndex(0, ListView.Beginning);
    }

    function focusSearch(): void {
        if (opened)
            input.forceActiveFocus();
    }

    function moveSelection(step: int): void {
        const last = resultItems.length - 1;
        if (last < 0)
            return;

        currentIndex = Math.max(0, Math.min(last, currentIndex + step));
        results.cancelFlick();
        results.positionViewAtIndex(currentIndex, ListView.Contain);
    }

    function activate(index: int): void {
        const item = resultItems[index];
        if (!opened || !item)
            return;

        if (mode === "apps") {
            opened = false;
            utils.launch(item);
            return;
        }

        const text = mode === "emoji" ? item.glyph : item.copyText;
        if (!text)
            return;

        // Copy while the launcher still has keyboard focus on Wayland.
        Quickshell.clipboardText = text;
        opened = false;
    }

    Utils.LauncherUtils {
        id: utils
    }

    IpcHandler {
        target: "launcher"

        function toggle(): void {
            if (launcher.opened) {
                launcher.opened = false;
                return;
            }

            input.clear();
            launcher.opened = true;
            Qt.callLater(launcher.focusSearch);
        }
    }

    PanelWindow {
        visible: launcher.opened

        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }
        mask: Region {
            item: launcherPanel
        }
        WlrLayershell.namespace: "qs-launcher"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        Rectangle {
            id: launcherPanel
            color: Theme.background
            radius: Theme.fontSize
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: Math.round(parent.height / 5 * 2)
            width: parent.width / 4
            height: body.implicitHeight + padding * 2
            clip: true
            readonly property int expandedHeight: Math.round(parent.height / 5)
            readonly property int padding: Theme.fontSize
            Behavior on height {
                enabled: launcher.opened
                NumberAnimation {
                    duration: 160
                    easing.type: Easing.OutCubic
                }
            }

            Column {
                id: body
                anchors.fill: parent
                anchors.margins: launcherPanel.padding
                spacing: 16
                RowLayout {
                    id: searchRow
                    width: parent.width
                    Canvas {
                        Layout.preferredWidth: Theme.fontSize * 2
                        Layout.preferredHeight: Theme.fontSize * 2
                        opacity: launcher.hasResults ? 1 : 0.3

                        readonly property color ink: Theme.text

                        onInkChanged: requestPaint()
                        onWidthChanged: requestPaint()
                        onHeightChanged: requestPaint()

                        onPaint: {
                            const ctx = getContext("2d");
                            const s = Math.min(width, height);

                            ctx.clearRect(0, 0, width, height);
                            ctx.strokeStyle = ink;
                            ctx.lineWidth = s * 0.055;
                            ctx.lineCap = "round";

                            ctx.beginPath();
                            ctx.arc(s * 0.42, s * 0.42, s * 0.24, 0, Math.PI * 2);
                            ctx.stroke();

                            ctx.beginPath();
                            ctx.moveTo(s * 0.59, s * 0.59);
                            ctx.lineTo(s * 0.80, s * 0.80);
                            ctx.stroke();
                        }
                    }

                    TextField {
                        id: input
                        focus: true
                        padding: 0
                        background: null
                        placeholderText: "Search apps…"
                        placeholderTextColor: Qt.alpha(Theme.text, 0.33)
                        color: Theme.text
                        selectionColor: Theme.text
                        selectedTextColor: Theme.background
                        font.family: Theme.fontFamily
                        font.pixelSize: Math.round(Theme.fontSize * 1.5)
                        font.weight: Font.Light
                        Layout.fillWidth: true

                        Keys.onPressed: event => {
                            const key = event.key;
                            const ctrl = event.modifiers & Qt.ControlModifier;
                            const up = key === Qt.Key_Up || (ctrl && key === Qt.Key_P);
                            const down = key === Qt.Key_Down || (ctrl && key === Qt.Key_N);
                            const enter = key === Qt.Key_Return || key === Qt.Key_Enter;
                            const dismiss = key === Qt.Key_Escape || (ctrl && key === Qt.Key_C);

                            if (up)
                                launcher.moveSelection(-1);
                            else if (down)
                                launcher.moveSelection(1);
                            else if (enter)
                                launcher.activate(launcher.currentIndex);
                            else if (dismiss)
                                launcher.opened = false;
                            else
                                return;

                            event.accepted = true;
                        }
                    }
                }
                ListView {
                    id: results

                    visible: launcher.hasResults
                    width: parent.width

                    clip: true
                    boundsBehavior: Flickable.StopAtBounds
                    height: Math.min(count * launcher.rowHeight, Math.max(0, launcherPanel.expandedHeight - launcherPanel.padding * 2 - searchRow.height - body.spacing))
                    interactive: contentHeight > height

                    delegate: Rectangle {
                        id: row

                        required property var modelData
                        required property int index

                        width: results.width
                        height: launcher.rowHeight
                        radius: 7
                        color: index === launcher.currentIndex ? Qt.alpha(Theme.text, 0.15) : "transparent"

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10
                            spacing: 10

                            IconImage {
                                visible: launcher.mode === "apps"
                                Layout.preferredWidth: 24
                                Layout.preferredHeight: 24

                                source: visible ? Quickshell.iconPath(row.modelData.icon || "application-x-executable", true) : ""
                            }

                            Text {
                                visible: launcher.mode !== "apps"
                                Layout.preferredWidth: 24
                                horizontalAlignment: Text.AlignHCenter
                                text: visible ? row.modelData.glyph : ""
                                textFormat: Text.PlainText
                                color: Theme.text
                                font.pixelSize: 21
                            }

                            Text {
                                Layout.fillWidth: true
                                text: row.modelData.name
                                textFormat: Text.PlainText
                                color: Theme.text
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSize
                                elide: Text.ElideRight
                            }
                        }

                        TapHandler {
                            onTapped: launcher.activate(row.index)
                        }
                    }

                    model: launcher.resultItems
                }
            }
        }
    }
}

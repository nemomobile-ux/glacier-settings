import QtQuick

QtObject {
    id: settings

    readonly property bool set: DeviceLockBackend.codeSet

    signal changed(var authenticationToken)
    signal changeAborted()
    signal cleared()
    signal clearAborted()

    function change(challengeCode) {
        DeviceLockBackend.change()
    }

    function cancel() {
        DeviceLockBackend.cancel()
    }

    property Connections backend: Connections {
        target: DeviceLockBackend
        function onCodeAccepted() { settings.changed("token") }
        function onChangeAborted() { settings.changeAborted() }
    }
}

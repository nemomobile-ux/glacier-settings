import QtQuick

QtObject {
    id: authenticator

    enum Method {
        NoAuthentication = 0,
        SecurityCode = 1,
        Fingerprint = 2,
        Confirmation = 4
    }

    readonly property int availableMethods: DeviceLockBackend.codeSet ? Authenticator.SecurityCode
                                                                      : Authenticator.NoAuthentication

    signal authenticated(var authenticationToken)
    signal aborted()

    function authenticate(challengeCode, methods) {
        DeviceLockBackend.authenticate()
    }

    property Connections backend: Connections {
        target: DeviceLockBackend
        function onAuthenticated() { authenticator.authenticated("token") }
    }
}

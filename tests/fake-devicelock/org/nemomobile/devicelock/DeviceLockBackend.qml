pragma Singleton
import QtQuick

// The nemo-devicelock daemon of the tests: the security code flow of HostAuthenticator in a few lines.
QtObject {
    property string code: ""
    readonly property bool codeSet: code !== ""
    property string state: "idle"
    property string newCode: ""
    property var calls: []

    // Feedback values of AuthenticationInput
    readonly property int enterSecurityCode: 1
    readonly property int enterNewSecurityCode: 2
    readonly property int repeatNewSecurityCode: 3
    readonly property int securityCodesDoNotMatch: 5
    readonly property int incorrectSecurityCode: 15

    signal authenticationStarted(int feedback)
    signal feedback(int feedback)
    signal authenticationEnded(bool confirmed)
    signal authenticated()
    signal codeAccepted()
    signal changeAborted()

    function reset(currentCode) {
        code = currentCode
        state = "idle"
        newCode = ""
        calls = []
    }

    function authenticate() {
        calls.push("authenticate")
        if (!codeSet) {
            authenticated()
            return
        }
        state = "authenticating"
        authenticationStarted(enterSecurityCode)
    }

    function change() {
        calls.push("change")
        state = codeSet ? "currentForChange" : "newCode"
        authenticationStarted(codeSet ? enterSecurityCode : enterNewSecurityCode)
    }

    function cancel() {
        calls.push("cancel")
        if (state === "currentForChange" || state === "newCode" || state === "repeatCode") {
            state = "idle"
            changeAborted()
            authenticationEnded(false)
        } else if (state === "authenticating") {
            state = "idle"
            authenticationEnded(false)
        }
    }

    function enterCode(entered) {
        calls.push("enter " + entered)
        if (state === "authenticating" || state === "currentForChange") {
            if (entered !== code) {
                feedback(incorrectSecurityCode)
            } else if (state === "authenticating") {
                state = "idle"
                authenticated()
                authenticationEnded(true)
            } else {
                state = "newCode"
                feedback(enterNewSecurityCode)
            }
        } else if (state === "newCode") {
            newCode = entered
            state = "repeatCode"
            feedback(repeatNewSecurityCode)
        } else if (state === "repeatCode") {
            if (entered !== newCode) {
                feedback(securityCodesDoNotMatch)
                state = "newCode"
                feedback(enterNewSecurityCode)
            } else {
                code = entered
                state = "idle"
                codeAccepted()
                authenticationEnded(true)
            }
        }
    }
}

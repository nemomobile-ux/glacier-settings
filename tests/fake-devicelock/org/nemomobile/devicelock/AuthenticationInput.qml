import QtQuick

QtObject {
    id: input

    enum Feedback {
        Authorize,
        EnterSecurityCode,
        EnterNewSecurityCode,
        RepeatNewSecurityCode,
        SuggestSecurityCode,
        SecurityCodesDoNotMatch,
        SecurityCodeInHistory,
        SecurityCodeExpired,
        SecurityCodeDueToExpire,
        PartialPrint,
        PrintIsUnclear,
        SensorIsDirty,
        SwipeFaster,
        SwipeSlower,
        UnrecognizedFinger,
        IncorrectSecurityCode,
        ContactSupport,
        TemporarilyLocked,
        PermanentlyLocked,
        UnlockToPerformOperation,
        SecurityCodeRequiredAfterReboot,
        UnrecognizedFingerLimitExceeded,
        NewSecurityCodeTooShort,
        NewSecurityCodeTooLong
    }

    enum Error {
        FunctionUnavailable,
        LockedByManager,
        MaximumAttemptsExceeded,
        Canceled,
        SoftwareError
    }

    property bool active
    property bool registered
    readonly property int minimumCodeLength: 5
    readonly property int maximumCodeLength: 42
    readonly property int maximumAttempts: -1

    signal authenticationStarted(int feedback, var data)
    signal authenticationUnavailable(int error, var data)
    signal authenticationEnded(bool confirmed)
    signal feedback(int feedback, var data)
    signal error(int error)

    function enterSecurityCode(code) {
        DeviceLockBackend.enterCode(code)
    }

    function cancel() {
        DeviceLockBackend.cancel()
    }

    function authorize() {
        DeviceLockBackend.calls.push("authorize")
    }

    property Connections backend: Connections {
        target: DeviceLockBackend
        function onAuthenticationStarted(feedback) { input.authenticationStarted(feedback, {}) }
        function onFeedback(feedback) { input.feedback(feedback, {}) }
        function onAuthenticationEnded(confirmed) { input.authenticationEnded(confirmed) }
    }
}

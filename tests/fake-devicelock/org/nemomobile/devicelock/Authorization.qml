import QtQuick

QtObject {
    enum Status {
        NoChallenge,
        ChallengeIssued,
        RequestingChallenge
    }

    property int status: Authorization.NoChallenge
    readonly property var challengeCode: status === Authorization.ChallengeIssued ? "challenge" : undefined
    readonly property int allowedMethods: 1

    signal challengeExpired()

    function requestChallenge() {
        status = Authorization.ChallengeIssued
    }

    function relinquishChallenge() {
        status = Authorization.NoChallenge
    }
}

import QtQuick

QtObject {
    property int automaticLocking: -1
    property bool showNotifications: true
    property Authorization authorization: Authorization {}

    function setAutomaticLocking(authenticationToken, value) {
        automaticLocking = value
    }
}

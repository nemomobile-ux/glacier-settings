# glacier-settings -p runs on its own session bus without service activation, in a new home folder
add_executable(qmlsettings_test qmlsettings_test.cpp)
target_compile_definitions(qmlsettings_test PRIVATE SETTINGS="$<TARGET_FILE:glacier-settings>"
    STEPS="${CMAKE_CURRENT_SOURCE_DIR}/open-page.steps")
target_link_libraries(qmlsettings_test Qt6::DBus Qt6::Test)
add_test(NAME qmlsettings COMMAND dbus-run-session --config-file=${CMAKE_SOURCE_DIR}/tests/session-bus.conf --
    $<TARGET_FILE:qmlsettings_test>)
# Glacier.Controls.Settings of this tree, as for tst_qml
set_tests_properties(qmlsettings PROPERTIES TIMEOUT 600 ENVIRONMENT
    "QT_QPA_PLATFORM=offscreen;QT_FORCE_STDERR_LOGGING=1;QML_IMPORT_PATH=${CMAKE_BINARY_DIR}/tests/imports")

# glacier-settings runs on its own session bus without service activation, in a new home folder
add_executable(prestart_test prestart_test.cpp)
target_compile_definitions(prestart_test PRIVATE SETTINGS="$<TARGET_FILE:glacier-settings>"
    UNIT="${CMAKE_SOURCE_DIR}/data/glacier-settings-prestart.service")
target_link_libraries(prestart_test Qt6::DBus Qt6::Test)
add_test(NAME prestart COMMAND dbus-run-session --config-file=${CMAKE_SOURCE_DIR}/tests/session-bus.conf --
    $<TARGET_FILE:prestart_test>)
# Glacier.Controls.Settings of this tree, as for tst_qml
set_tests_properties(prestart PROPERTIES TIMEOUT 600 ENVIRONMENT
    "QT_QPA_PLATFORM=offscreen;QT_FORCE_STDERR_LOGGING=1;QML_IMPORT_PATH=${CMAKE_BINARY_DIR}/tests/imports")

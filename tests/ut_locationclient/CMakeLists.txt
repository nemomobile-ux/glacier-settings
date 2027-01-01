# LocationClient against a fake locationd settings service on a private bus
add_executable(ut_locationclient ut_locationclient.cpp ${CMAKE_SOURCE_DIR}/src/plugins/location/locationclient.cpp)
target_include_directories(ut_locationclient PRIVATE ${CMAKE_SOURCE_DIR}/src/plugins/location)
target_link_libraries(ut_locationclient Qt6::DBus Qt6::Test)
add_test(NAME ut_locationclient COMMAND dbus-run-session --config-file=${CMAKE_SOURCE_DIR}/tests/session-bus.conf --
    $<TARGET_FILE:ut_locationclient>)

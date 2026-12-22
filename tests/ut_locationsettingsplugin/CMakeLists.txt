add_executable(ut_locationsettingsplugin ut_locationsettingsplugin.cpp
    ${CMAKE_SOURCE_DIR}/src/plugins/location/locationsettingsplugin.cpp)
target_include_directories(ut_locationsettingsplugin PRIVATE ${CMAKE_SOURCE_DIR}/src/lib
    ${CMAKE_SOURCE_DIR}/src/plugins/location)
target_link_libraries(ut_locationsettingsplugin Glacier::Settings Qt6::Positioning Qt6::Test)
add_test(NAME ut_locationsettingsplugin COMMAND ut_locationsettingsplugin)

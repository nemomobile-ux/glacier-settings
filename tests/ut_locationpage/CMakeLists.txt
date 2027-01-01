find_package(Qt6 COMPONENTS QuickTest REQUIRED)

add_executable(ut_locationpage ut_locationpage.cpp ${CMAKE_SOURCE_DIR}/src/plugins/location/locationclient.cpp)
target_include_directories(ut_locationpage PRIVATE ${CMAKE_SOURCE_DIR}/src/lib ${CMAKE_SOURCE_DIR}/src/plugins/location)
target_link_libraries(ut_locationpage Glacier::Settings Qt6::DBus Qt6::Qml Qt6::QuickTest)
# tests/run-valgrind.sh starts the test without the arguments of ctest
target_compile_definitions(ut_locationpage PRIVATE QUICK_TEST_SOURCE_DIR="${CMAKE_CURRENT_SOURCE_DIR}")
add_test(NAME ut_locationpage COMMAND ut_locationpage -import ${CMAKE_CURRENT_BINARY_DIR}/../imports
    -input ${CMAKE_CURRENT_SOURCE_DIR})
set_tests_properties(ut_locationpage PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen;QT_QUICK_CONTROLS_STYLE=Nemo")

add_executable(ut_timezonesmodel ut_timezonesmodel.cpp)
target_include_directories(ut_timezonesmodel PRIVATE ${CMAKE_SOURCE_DIR}/src/lib)
target_link_libraries(ut_timezonesmodel Glacier::Settings Qt6::Test)
add_test(NAME ut_timezonesmodel COMMAND ut_timezonesmodel)

find_package(Qt6 COMPONENTS Test REQUIRED)

add_subdirectory(ut_locationsettingsplugin)
add_subdirectory(ut_timezonesmodel)
add_subdirectory(prestart)

# QML tests of the settings pages: the Glacier.Controls.Settings components of this tree come first in the import path.
find_program(QMLTESTRUNNER qmltestrunner PATHS ${QT6_INSTALL_PREFIX}/${QT6_INSTALL_BINS} /usr/lib64/qt6/bin
    /usr/lib/qt6/bin REQUIRED)
file(COPY ${CMAKE_SOURCE_DIR}/src/qml/components/
    DESTINATION ${CMAKE_CURRENT_BINARY_DIR}/imports/Glacier/Controls/Settings)
add_test(NAME tst_qml
    COMMAND ${QMLTESTRUNNER} -import ${CMAKE_CURRENT_BINARY_DIR}/imports -input ${CMAKE_CURRENT_SOURCE_DIR}/qml)
set_tests_properties(tst_qml PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen;QT_QUICK_CONTROLS_STYLE=Nemo")
# The About page with a fake BluezQt.Manager that has an adapter
add_test(NAME tst_qml_bluetooth
    COMMAND ${QMLTESTRUNNER} -import ${CMAKE_CURRENT_BINARY_DIR}/imports -import ${CMAKE_CURRENT_SOURCE_DIR}/fake-bluezqt
        -input ${CMAKE_CURRENT_SOURCE_DIR}/qml-bluetooth)
set_tests_properties(tst_qml_bluetooth PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen;QT_QUICK_CONTROLS_STYLE=Nemo")
add_subdirectory(ut_locationpage)
add_subdirectory(ut_locationclient)
# The device lock page with a fake nemo-devicelock daemon
add_test(NAME tst_qml_devicelock
    COMMAND ${QMLTESTRUNNER} -import ${CMAKE_CURRENT_BINARY_DIR}/imports
        -import ${CMAKE_CURRENT_SOURCE_DIR}/fake-devicelock -input ${CMAKE_CURRENT_SOURCE_DIR}/qml-devicelock)
set_tests_properties(tst_qml_devicelock PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen;QT_QUICK_CONTROLS_STYLE=Nemo")
add_subdirectory(qmlsettings)
# The main window and the selection pages with fake plugins, a fake time zone and a fake profile
add_test(NAME tst_qml_navigation
    COMMAND ${QMLTESTRUNNER} -import ${CMAKE_CURRENT_BINARY_DIR}/imports
        -import ${CMAKE_CURRENT_SOURCE_DIR}/fake-navigation -input ${CMAKE_CURRENT_SOURCE_DIR}/qml-navigation)
set_tests_properties(tst_qml_navigation PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen;QT_QUICK_CONTROLS_STYLE=Nemo")
# The VPN editor with a fake Connman VpnModel
add_test(NAME tst_qml_vpn
    COMMAND ${QMLTESTRUNNER} -import ${CMAKE_CURRENT_BINARY_DIR}/imports -import ${CMAKE_CURRENT_SOURCE_DIR}/fake-vpn
        -input ${CMAKE_CURRENT_SOURCE_DIR}/qml-vpn)
set_tests_properties(tst_qml_vpn PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen;QT_QUICK_CONTROLS_STYLE=Nemo")
# Settings pages with fake mce, profiled, dconf and themes
add_test(NAME tst_qml_pages
    COMMAND ${QMLTESTRUNNER} -import ${CMAKE_CURRENT_BINARY_DIR}/imports
        -import ${CMAKE_CURRENT_SOURCE_DIR}/fake-pages -input ${CMAKE_CURRENT_SOURCE_DIR}/qml-pages)
set_tests_properties(tst_qml_pages PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen;QT_QUICK_CONTROLS_STYLE=Nemo")

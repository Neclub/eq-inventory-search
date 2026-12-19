cmake_minimum_required(VERSION 3.22)

# cmcldeps (resource-file dependency scanning) fails to start when the project
# path contains spaces; the .rc file has no includes worth tracking.
set(CMAKE_NINJA_CMCLDEPS_RC OFF)

project(EQOfflineInventory VERSION 3.1.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 6.5 REQUIRED COMPONENTS Core Gui Qml Quick QuickControls2 Concurrent Network Svg Test)

qt_standard_project_setup(REQUIRES 6.5)

if(MSVC)
    # C4702 (unreachable code) is raised by the optimizer inside Qt's own
    # headers in Release builds and cannot be silenced per-header.
    add_compile_options(/W4 /permissive- /utf-8 /wd4702)
endif()

# Parsing and file selection, shared by the app and the tests.
add_library(inventory_core STATIC
    src/InventoryTypes.h
    src/InventoryParser.h
    src/InventoryParser.cpp
    src/UpdateRelease.h
    src/UpdateRelease.cpp
)
target_include_directories(inventory_core PUBLIC src)
target_link_libraries(inventory_core PUBLIC Qt6::Core)

option(EQ_BUILD_APP "Build the desktop app (off builds only the parser and tests)" ON)

if(EQ_BUILD_APP)
qt_add_executable(EQOfflineInventory WIN32
    src/main.cpp
    src/InventoryStore.h
    src/InventoryStore.cpp
    src/ResultsModel.h
    src/ResultsModel.cpp
    src/RosterModel.h
    src/RosterModel.cpp
    src/UpdateChecker.h
    src/UpdateChecker.cpp
    assets/app.rc
)

set(EQ_QML_FILES
    qml/Main.qml
    qml/Theme.qml
    qml/AppHeader.qml
    qml/HelpMenu.qml
    qml/Card.qml
    qml/Kicker.qml
    qml/AppButton.qml
    qml/IconGlyph.qml
    qml/CheckMark.qml
    qml/RosterPanel.qml
    qml/CharacterChip.qml
    qml/AppMenuItem.qml
    qml/CommandCopyRow.qml
    qml/ThemeSwatch.qml
    qml/ThemePicker.qml
    qml/FilterPanel.qml
    qml/Chip.qml
    qml/AppTextField.qml
    qml/AppComboBox.qml
    qml/ResultsCard.qml
    qml/ResultsTable.qml
    qml/EmptyState.qml
    qml/DialogCard.qml
    qml/StatusStrip.qml
    qml/ChestMark.qml
    qml/UpdateDialog.qml
)

# Place every QML file at the module root next to its qmldir, so the Theme
# singleton and relative asset paths resolve the same from every file.
foreach(_qml IN LISTS EQ_QML_FILES)
    get_filename_component(_name "${_qml}" NAME)
    set_source_files_properties("${_qml}" PROPERTIES QT_RESOURCE_ALIAS "${_name}")
endforeach()
set_source_files_properties(qml/Theme.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)

qt_add_qml_module(EQOfflineInventory
    URI EQInventory
    VERSION 1.0
    QML_FILES ${EQ_QML_FILES}
    RESOURCES
        assets/icon-256.png
        assets/icon-48.png
)

target_link_libraries(EQOfflineInventory PRIVATE
    inventory_core
    Qt6::Gui
    Qt6::Qml
    Qt6::Quick
    Qt6::QuickControls2
    Qt6::Concurrent
    Qt6::Network
)

set_target_properties(EQOfflineInventory PROPERTIES
    OUTPUT_NAME "EQOfflineInventory"
)
target_compile_definitions(EQOfflineInventory PRIVATE PROJECT_VERSION="${PROJECT_VERSION}")

# build/app/ holds everything the installed app needs: the exe, the Qt runtime, and the MSVC runtime DLLs.
# The MSVC DLLs ship app-local (not vc_redist) so the per-user installer never needs admin rights.
# It is rebuilt from scratch on every build so no stale files end up in the installer.
get_target_property(_qmake Qt6::qmake IMPORTED_LOCATION)
get_filename_component(_qt_bin "${_qmake}" DIRECTORY)
find_program(WINDEPLOYQT windeployqt HINTS "${_qt_bin}" REQUIRED)

set(CMAKE_INSTALL_SYSTEM_RUNTIME_LIBS_SKIP TRUE)
include(InstallRequiredSystemLibraries)

set(EQ_STAGE_DIR "${CMAKE_CURRENT_BINARY_DIR}/app")
add_custom_target(stage_app ALL
    COMMAND "${CMAKE_COMMAND}" -E rm -rf "${EQ_STAGE_DIR}"
    COMMAND "${CMAKE_COMMAND}" -E make_directory "${EQ_STAGE_DIR}"
    COMMAND "${CMAKE_COMMAND}" -E copy "$<TARGET_FILE:EQOfflineInventory>" "${EQ_STAGE_DIR}"
    COMMAND "${WINDEPLOYQT}" --qmldir "${CMAKE_CURRENT_SOURCE_DIR}/qml"
            --no-translations --no-system-d3d-compiler --no-opengl-sw --no-compiler-runtime
            "${EQ_STAGE_DIR}/EQOfflineInventory.exe"
    COMMAND "${CMAKE_COMMAND}" -E copy ${CMAKE_INSTALL_SYSTEM_RUNTIME_LIBS} "${EQ_STAGE_DIR}"
    COMMENT "Staging the app into build/app/"
    VERBATIM)
add_dependencies(stage_app EQOfflineInventory)

# dist/ holds only the finished Windows Installer (.msi), built by WiX Toolset v5 from build/app/.
# An .msi avoids unsigned PE installer-stub heuristics (Inno Setup / LZMA overlays).
find_program(WIX_EXE wix HINTS "${CMAKE_CURRENT_SOURCE_DIR}/.tools/wix")
if(NOT WIX_EXE)
    message(FATAL_ERROR "WiX Toolset v5 was not found. Run: dotnet tool install --tool-path .tools/wix wix --version 5.0.2")
endif()
set(EQ_DIST_DIR "${CMAKE_CURRENT_SOURCE_DIR}/dist")
file(TO_NATIVE_PATH "${EQ_STAGE_DIR}" _stage_native)
file(TO_NATIVE_PATH "${EQ_DIST_DIR}" _dist_native)
file(TO_NATIVE_PATH "${CMAKE_CURRENT_SOURCE_DIR}" _root_native)
add_custom_target(installer ALL
    COMMAND "${CMAKE_COMMAND}" -E rm -rf "${EQ_DIST_DIR}"
    COMMAND "${CMAKE_COMMAND}" -E make_directory "${EQ_DIST_DIR}"
    COMMAND "${WIX_EXE}" build -arch x64 -pdbtype none
            -d "AppVersion=${PROJECT_VERSION}"
            -d "StageDir=${_stage_native}"
            -d "RootDir=${_root_native}"
            "${CMAKE_CURRENT_SOURCE_DIR}/installer/EQOfflineInventory.wxs"
            -o "${_dist_native}\\EQOfflineInventory-Setup-${PROJECT_VERSION}.msi"
    COMMENT "Building the MSI installer into dist/"
    VERBATIM)
add_dependencies(installer stage_app)
endif()

# Renders assets/icon.svg into the PNG and ICO files the app ships with.
qt_add_executable(icon_forge tools/icon_forge.cpp)
target_link_libraries(icon_forge PRIVATE Qt6::Gui Qt6::Svg)
set_target_properties(icon_forge PROPERTIES WIN32_EXECUTABLE FALSE)

enable_testing()
qt_add_executable(parser_tests tests/parser_tests.cpp)
target_link_libraries(parser_tests PRIVATE inventory_core Qt6::Test)
set_target_properties(parser_tests PROPERTIES WIN32_EXECUTABLE FALSE)
target_compile_definitions(parser_tests PRIVATE
    SAMPLE_DIR="${CMAKE_CURRENT_SOURCE_DIR}/Design INFO/Inventory File Examples")
add_test(NAME parser_tests COMMAND parser_tests)
# windeployqt only copies what the app uses, so Qt6Test.dll must come from Qt's bin folder.
set_tests_properties(parser_tests PROPERTIES
    ENVIRONMENT_MODIFICATION "PATH=path_list_prepend:$<TARGET_FILE_DIR:Qt6::Core>")

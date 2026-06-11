cmake_minimum_required(VERSION 3.21)
project(MultiLanguage VERSION 1.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 REQUIRED COMPONENTS Core Gui Quick LinguistTools)

qt_standard_project_setup()

qt_add_executable(MultiLanguage
    main.cpp
)

qt_add_qml_module(MultiLanguage
    URI MultiLanguage
    VERSION 1.0
    QML_FILES
        main.qml
)

qt_add_translations(MultiLanguage
    TS_FILES
        translations/app_en.ts
        translations/app_tr.ts
)

target_link_libraries(MultiLanguage PRIVATE
    Qt6::Core
    Qt6::Gui
    Qt6::Quick
)

set_target_properties(MultiLanguage PROPERTIES
    WIN32_EXECUTABLE TRUE
    MACOSX_BUNDLE TRUE
)

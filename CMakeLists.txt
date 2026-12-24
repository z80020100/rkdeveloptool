# Project name
set (PROJECT_NAME "rkDevelopTool_Mac")

# The version number.
file (STRINGS configure.ac AC_INIT_LINE REGEX "^AC_INIT")
string (REGEX MATCH "[0-9]+[.][0-9.]*[0-9]" RKDevelopTool_Mac_PACKAGE_VERSION "${AC_INIT_LINE}")
set_property (DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS configure.ac)

file (GLOB LOCAL_CPP_FILES *.cpp)
set (SOURCE_FILES ${SOURCE_FILES} ${LOCAL_CPP_FILES})

file (GLOB LOCAL_H_FILES *.h)
set (HEADER_FILES ${HEADER_FILES} ${LOCAL_H_FILES})

cmake_minimum_required (VERSION 3.10)
project (${PROJECT_NAME})

find_package (PkgConfig REQUIRED)
pkg_check_modules (LIBUSB1 REQUIRED IMPORTED_TARGET libusb-1.0)

# Turn off build log
# set (CMAKE_VERBOSE_MAKEFILE ON)

# Configure a header file to pass some of the CMake settings
# to the source code
configure_file (
    "${PROJECT_SOURCE_DIR}/config.h.in"
    "${PROJECT_BINARY_DIR}/config.h"
    )

# Check the commit in each build
add_custom_target (build_version
    COMMAND "${PROJECT_SOURCE_DIR}/build-version.sh" "${PROJECT_BINARY_DIR}/build_version.h"
    BYPRODUCTS "${PROJECT_BINARY_DIR}/build_version.h"
    )

# main.cpp holds the build date and must compile again after a change in any file
set_source_files_properties ("${PROJECT_SOURCE_DIR}/main.cpp" PROPERTIES
    COMPILE_FLAGS "-DBUILD_DATE='\"'`date +%Y%m%d`'\"'"
    OBJECT_DEPENDS "${SOURCE_FILES};${HEADER_FILES}"
    )

# add the binary tree to the search path for include files
# so that we will find config.h and build_version.h
include_directories (
    "${PROJECT_BINARY_DIR}"
    "${PROJECT_SOURCE_DIR}"
    )

add_executable (${PROJECT_NAME} ${SOURCE_FILES})
add_dependencies (${PROJECT_NAME} build_version)

target_link_libraries (
    "${PROJECT_NAME}"
    PkgConfig::LIBUSB1
    )


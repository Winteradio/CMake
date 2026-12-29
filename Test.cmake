# ------ Set the options for the test ------- #
message(STATUS "# Set the options for the test : ${PROJECT_NAME}")

include(FetchContent)
include(GoogleTest)

# Include this file in the root CMakeLists.txt, ctest reads the tests from the root of the build directory
enable_testing()

set(BUILD_GMOCK OFF CACHE BOOL "Build the googlemock" FORCE)
set(INSTALL_GTEST OFF CACHE BOOL "Install the googletest" FORCE)

# The googletest links the static runtime by default, but the projects link the dynamic runtime
set(gtest_force_shared_crt ON CACHE BOOL "Use the dynamic runtime" FORCE)

FetchContent_Declare(
	googletest
	GIT_REPOSITORY https://github.com/google/googletest.git
	GIT_TAG v1.17.0
	GIT_SHALLOW TRUE
)
FetchContent_MakeAvailable(googletest)

# ------ Create the test program ------- #
function(create_test)
	cmake_parse_arguments(
		ARG # Options / Single Value / Multi Value
		""
		"TARGET_NAME;"
		"SOURCES;INCLUDE_DIRS;LIBRARIES;"
		${ARGN})

	if (NOT DEFINED ARG_TARGET_NAME)
		set(ARG_TARGET_NAME ${PROJECT_NAME})
		message(DEBUG "# Debug : The test will use the project name as the target name")
	endif()

	if (NOT DEFINED ARG_SOURCES)
		message(FATAL_ERROR "# Fatal Error : The test(${ARG_TARGET_NAME}) must have a source file")
	endif()

	message(STATUS "# Create the test : ${ARG_TARGET_NAME}")

	add_executable(${ARG_TARGET_NAME} ${ARG_SOURCES})

	target_include_directories(${ARG_TARGET_NAME} PRIVATE ${ARG_INCLUDE_DIRS})
	target_link_libraries(${ARG_TARGET_NAME} PRIVATE ${ARG_LIBRARIES} GTest::gtest_main)

	# The shared libraries are in the same directory
	set_target_properties(${ARG_TARGET_NAME} PROPERTIES RUNTIME_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR})

	gtest_discover_tests(${ARG_TARGET_NAME})
endfunction()

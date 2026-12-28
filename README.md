# CMake

Shared CMake functions that build and install my C++ libraries the same way.

| | |
|---|---|
| **Tech** | CMake 3.20+, C++17 |
| **Result** | One shared submodule configures static, shared, and header-only targets across six C++ repositories. |
| **Details** | [Game Engine portfolio page](https://winteradio.github.io/en/engine.html) |

## Design

- **Library.cmake.** Defines `create_library` and `install_library` to set up targets, Windows DLL symbol exports, and header installation in one place.
- **Project.cmake.** Defines `project_options` to enable C++17 and apply the same MSVC, GNU, or Clang compiler flags across modules.
- **INTERFACE target detection.** Both `install_library` and `project_options` check the target type and switch `PUBLIC` or `PRIVATE` to `INTERFACE` for header-only targets (targets with no compiled objects). That lets callers keep default arguments without CMake errors.
- **ExternalProject.cmake.** Defines `add_external_library` around `ExternalProject_Add` to fetch, build, and link external Git dependencies.

## Example

```cmake
cmake_minimum_required(VERSION 3.20)
set(PROJECT_NAME MyLibrary)
project(${PROJECT_NAME} LANGUAGES CXX)

include(${CMAKE_SOURCE_DIR}/external/CMake/Library.cmake)
include(${CMAKE_SOURCE_DIR}/external/CMake/Project.cmake)

set(LIBRARY_TYPE "SHARED" CACHE STRING "Build a shared or static library")
set(HEADER_LIST ${CMAKE_CURRENT_SOURCE_DIR}/include/MyLibrary.h)
set(SOURCE_LIST ${CMAKE_CURRENT_SOURCE_DIR}/src/MyLibrary.cpp)

create_library(
	LIBRARY_TYPE ${LIBRARY_TYPE}
	TARGET_NAME ${PROJECT_NAME}
	PUBLIC_HEADERS ${HEADER_LIST}
	PRIVATE_SOURCES ${SOURCE_LIST}
)

install_library(
	TARGET_NAME ${PROJECT_NAME}
	INCLUDE_DIRS ${CMAKE_CURRENT_SOURCE_DIR}/include
)

project_options()
```

For a header-only library such as [Container](https://github.com/Winteradio/Container), set `LIBRARY_TYPE` to `INTERFACE` and omit `PRIVATE_SOURCES`.

## Build

This repository has no build of its own; add it as a Git submodule at `external/CMake` and include the files you need.

```powershell
git submodule add https://github.com/Winteradio/CMake.git external/CMake
```

Used on Windows with MSVC.

## Limits

- Passing `LIBRARY_TYPE MODULE` to `create_library` can silently create a static library instead of a module library.
- `add_external_library` always passes `-DBUILD_DEMO_FILE=OFF` regardless of what the caller sets.
- `project_options` accepts only `MSVC`, `GNU`, and `Clang` and applies compiler flags directory-wide.
- Including `ExternalProject.cmake` requires the `${PROJECT_NAME}` target to exist beforehand.

## Related

Included at `external/CMake` by [Game-Engine](https://github.com/Winteradio/Game-Engine), [ECS-with-Scene-and-Node](https://github.com/Winteradio/ECS-with-Scene-and-Node), [MemoryPool](https://github.com/Winteradio/MemoryPool), [Reflection](https://github.com/Winteradio/Reflection), [Container](https://github.com/Winteradio/Container), and [Log](https://github.com/Winteradio/Log).

## License

MIT

# CMake

Shared CMake functions that build and install my C++ libraries the same way.

| | |
|---|---|
| **Tech** | CMake 3.20+, C++17 |
| **Result** | One shared submodule configures static, shared, and header-only targets across six C++ repositories. |
| **Details** | [Game Engine portfolio page](https://winteradio.github.io/en/engine.html) |

## Design

### Files

| File | Function | Role |
|---|---|---|
| `Library.cmake` | `create_library`, `install_library` | Target, Windows DLL symbol export, header installation |
| `Project.cmake` | `project_options` | C++17 and shared compiler flags for MSVC, GNU, and Clang |
| `Test.cmake` | `create_test` | Fetches googletest v1.17.0 and registers the tests with `ctest` |
| `ExternalProject.cmake` | `add_external_library` | Fetches, builds, and links an external Git dependency |

### Header-Only Targets

- `install_library` and `project_options` check the type of the target
- `PUBLIC` and `PRIVATE` switch to `INTERFACE` when the target has no compiled objects
- Callers keep the default arguments without a CMake error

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

### Tests

```cmake
include(${CMAKE_SOURCE_DIR}/external/CMake/Test.cmake)

create_test(
	TARGET_NAME MyLibraryTest
	SOURCES ${CMAKE_CURRENT_SOURCE_DIR}/test/main.cpp
	LIBRARIES ${PROJECT_NAME}
)
```

### Header-Only Library

For a header-only library such as [Container](https://github.com/Winteradio/Container), set `LIBRARY_TYPE` to `INTERFACE` and omit `PRIVATE_SOURCES`.

## Build

- This repository has no build of its own
- Tested on Windows (MSVC) and Linux (GCC 13, Clang 18)
- Add it as a submodule at `external/CMake` and include the files you need

```sh
git submodule add https://github.com/Winteradio/CMake.git external/CMake
```

## Limits

- `project_options` accepts only `MSVC`, `GNU`, and `Clang`, and applies the flags to the whole directory
- `Test.cmake` must be included from the root `CMakeLists.txt`, otherwise `ctest` does not find the tests
- `ExternalProject.cmake` needs the `${PROJECT_NAME}` target to exist first

## Related

Included at `external/CMake` by:

- [Game-Engine](https://github.com/Winteradio/Game-Engine)
- [ECS](https://github.com/Winteradio/ECS-with-Scene-and-Node)
- [MemoryPool](https://github.com/Winteradio/MemoryPool)
- [Reflection](https://github.com/Winteradio/Reflection)
- [Container](https://github.com/Winteradio/Container)
- [Log](https://github.com/Winteradio/Log)

## License

MIT

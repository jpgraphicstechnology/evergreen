# Building Evergreen

You'll need CMake 3.21+, Visual Studio 2019 C++ tools, vcpkg, and the Vulkan SDK.
Set `VCPKG_ROOT` to your bootstrapped vcpkg checkout. Restart VS Code after changing environment variables.

## Build

From the repo root:

```powershell
.\scripts\build.bat
```

Add `Release` for a Release build. Libraries go under `build/vs2019-x64/`.

In VS Code, select the `windows-vs2019` configure preset and run **CMake: Configure**.

## Install and use

```powershell
.\scripts\install.bat
```

This builds both configurations and installs headers, libraries, and CMake package files into `build/install/`.
Pass another location as the first argument to install elsewhere.

In an application's CMake file:

```cmake
find_package(evergreen 0.1 CONFIG REQUIRED)
target_link_libraries(your_application PRIVATE evergreen::evergreen)
```

Set `CMAKE_PREFIX_PATH` to the install location when configuring the application.
Provide SDL3 and spdlog through its vcpkg manifest, and Vulkan through the SDK.
Keep compiler, architecture, runtime, and dependency versions compatible.
Reinstall after changing library code or public headers.

## Other scripts

| Script | What it does |
| --- | --- |
| `shaders.bat` | Compiles shaders separately |
| `format.bat` | Formats C++ files |
| `clear.bat` | Deletes this repo's build directory |
| `full.bat [Release]` | Formats, builds, and compiles shaders |

Public headers live in `include/evergreen/`; implementation lives in `src/`.
Shader sources live in `shaders/src/`; generated files go under `build/`.


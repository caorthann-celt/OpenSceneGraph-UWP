# UWP build

This is the small x64 UWP build used by OpenMW. It keeps OpenSceneGraph static and only enables the plugins the port needs. If another project needs more, they can be added in `build-core.ps1`.

Before starting, make sure you have Visual Studio 2022 with the C++ UWP tools, CMake, the Windows 10 SDK, vcpkg with the `x64-uwp-static-md` triplet, and the SDL2/Mesa UWP depot.

Point the build at vcpkg and the SDL2/Mesa depot:

```powershell
$env:VCPKG_ROOT = "C:\path\to\vcpkg"
$env:UWP_DEPS_ROOT = "C:\path\to\uwp-dep"
```

Next, install the UWP dependencies from the repository root:

```powershell
$overlay = (Resolve-Path .\PlatformSpecifics\UWP\vcpkg-ports).Path
& "$env:VCPKG_ROOT\vcpkg.exe" install freetype:x64-uwp-static-md libjpeg-turbo:x64-uwp-static-md libpng:x64-uwp-static-md collada-dom:x64-uwp-static-md "--overlay-ports=$overlay"
```

The COLLADA DOM overlay uses the tested [UWP fork](https://github.com/caorthann-celt/collada-dom-UWP/tree/uwp), pinned at commit `1f19e026d15a7e7a19c58a393312bd9dc2194746` so the same source is used each time.

Once those are in place, build OpenSceneGraph from the repository root:

```powershell
.\PlatformSpecifics\UWP\build-core.ps1
```

The finished libraries will be in `PlatformSpecifics/UWP/build/release/lib`. If you need symbols for a debugging pass, add `-Configuration RelWithDebInfo`.

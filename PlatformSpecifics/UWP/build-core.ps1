param(
    [string]$Configuration = "Release",
    [string]$WindowsSdkVersion = "10.0.19041.0"
)

$ErrorActionPreference = "Stop"

if (-not $env:VCPKG_ROOT) {
    throw "Set VCPKG_ROOT to the vcpkg checkout."
}

if (-not $env:UWP_DEPS_ROOT) {
    throw "Set UWP_DEPS_ROOT to the SDL2 and Mesa UWP depot."
}

$sourceRoot = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path
$buildRoot = Join-Path $PSScriptRoot "build/$($Configuration.ToLowerInvariant())"
$toolchain = Join-Path $env:VCPKG_ROOT "scripts/buildsystems/vcpkg.cmake"
$vcpkgInstalled = Join-Path $env:VCPKG_ROOT "installed/x64-uwp-static-md"
$mesaInclude = Join-Path $env:UWP_DEPS_ROOT "x64/include/SDL2"
$colladaInclude = Join-Path $vcpkgInstalled "include/collada-dom2.5"
$colladaLibrary = Join-Path $vcpkgInstalled "lib/collada-dom2.5-dp-vc140-mt.lib"
$colladaDebugLibrary = Join-Path $vcpkgInstalled "debug/lib/collada-dom2.5-dp-vc140-mt.lib"
$uriparserLibrary = Join-Path $vcpkgInstalled "lib/uriparser.lib"

if (-not (Test-Path $toolchain)) {
    throw "The vcpkg toolchain was not found."
}

if (-not (Test-Path (Join-Path $mesaInclude "SDL_opengl.h"))) {
    throw "The SDL2 OpenGL headers were not found."
}

if (-not (Test-Path $colladaLibrary)) {
    throw "The UWP COLLADA DOM library was not found."
}

$cmakeArgs = @(
    "-S", $sourceRoot,
    "-B", $buildRoot,
    "-G", "Visual Studio 17 2022",
    "-A", "x64",
    "-DCMAKE_SYSTEM_NAME=WindowsStore",
    "-DCMAKE_SYSTEM_VERSION=$WindowsSdkVersion",
    "-DCMAKE_TOOLCHAIN_FILE=$toolchain",
    "-DVCPKG_TARGET_TRIPLET=x64-uwp-static-md",
    "-DCMAKE_POLICY_VERSION_MINIMUM=3.5",
    "-DOPENGL_PROFILE=GL2",
    "-DOPENGL_INCLUDE_DIR=$mesaInclude",
    "-DOPENGL_HEADER1=#include <SDL_opengl.h>",
    "-DOSG_WINDOWING_SYSTEM=None",
    "-DOSG_USE_UTF8_FILENAME=ON",
    "-DDYNAMIC_OPENSCENEGRAPH=OFF",
    "-DDYNAMIC_OPENTHREADS=OFF",
    "-DBUILD_OSG_APPLICATIONS=OFF",
    "-DBUILD_OSG_EXAMPLES=OFF",
    "-DBUILD_OSG_PLUGINS_BY_DEFAULT=OFF",
    "-DBUILD_OSG_PLUGIN_BMP=ON",
    "-DBUILD_OSG_PLUGIN_DAE=ON",
    "-DBUILD_OSG_PLUGIN_DDS=ON",
    "-DBUILD_OSG_PLUGIN_FREETYPE=ON",
    "-DBUILD_OSG_PLUGIN_JPEG=ON",
    "-DBUILD_OSG_PLUGIN_OSG=ON",
    "-DBUILD_OSG_PLUGIN_PNG=ON",
    "-DBUILD_OSG_PLUGIN_TGA=ON",
    "-DBUILD_OSG_DEPRECATED_SERIALIZERS=OFF",
    "-DCOLLADA_INCLUDE_DIR=$colladaInclude",
    "-DCOLLADA_STATIC_LIBRARY=$colladaLibrary",
    "-DCOLLADA_STATIC_LIBRARY_DEBUG=$colladaDebugLibrary",
    "-DCOLLADA_URIPARSER_LIBRARY=$uriparserLibrary",
    "-DCOLLADA_BOOST_FILESYSTEM_LIBRARY=",
    "-DCOLLADA_BOOST_SYSTEM_LIBRARY=",
    "-DCOLLADA_PCRECPP_LIBRARY=",
    "-DCOLLADA_PCRE_LIBRARY=",
    "-DOSG_TEXT_USE_FONTCONFIG=OFF",
    "-DOSG_DETERMINE_WIN_VERSION=OFF",
    "-D_OPENTHREADS_ATOMIC_USE_WIN32_INTERLOCKED=1"
)

& cmake @cmakeArgs
if ($LASTEXITCODE -ne 0) {
    exit $LASTEXITCODE
}

$targets = @(
    "osgAnimation",
    "osgDB",
    "osgGA",
    "osgFX",
    "osgParticle",
    "osgText",
    "osgUtil",
    "osgShadow",
    "osgSim",
    "osgViewer",
    "osgdb_bmp",
    "osgdb_dae",
    "osgdb_dds",
    "osgdb_freetype",
    "osgdb_jpeg",
    "osgdb_osg",
    "osgdb_png",
    "osgdb_serializers_osg",
    "osgdb_tga"
)

& cmake --build $buildRoot --config $Configuration --target $targets --parallel
exit $LASTEXITCODE

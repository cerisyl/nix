{ 
  stdenv, lib, fetchFromGitHub, makeDesktopItem, copyDesktopItems, makeWrapper,
  alsa-lib, fribidi, pulseaudio, libX11, libxext, libxrandr, libXcursor,
  libXfixes, libXi, libXScrnSaver, libXtst, dbus, ibus, systemd, mesa,
  libxkbcommon, vulkan-headers, vulkan-loader, wayland, wayland-protocols,
  libdrm, libusb1, libdecor, pipewire, libthai, liburing,
  cmake, ninja, pkg-config,
  aubio, ffmpeg, freetype, iir1, libmad, libogg, libGL, sdl3, stb, libvorbis
}: let
  name    = "arrowvortex-together";
  version = "1.1.0-mp";
in stdenv.mkDerivation rec {
  inherit name version;
  arch = "amd64";
  nativeBuildInputs = [ cmake ninja pkg-config copyDesktopItems makeWrapper ];
  buildInputs = [
    alsa-lib fribidi pulseaudio libX11 libxext libxrandr libXcursor
    libXfixes libXi libXScrnSaver libXtst dbus ibus systemd mesa
    libxkbcommon vulkan-headers vulkan-loader wayland wayland-protocols
    libdrm libusb1 libdecor pipewire libthai liburing
    # vcpkg deps
    aubio ffmpeg freetype iir1 libmad libogg libGL sdl3 stb libvorbis
  ];

  src = fetchFromGitHub {
    owner = "Cuckson";
    repo  = name;
    tag   = version;
    hash  = "sha256-7mKCIWnCM3Aq34IwYG10dV1zd2kLGCtUR7npXNI59PI=";
  };

  cmakeFlags = [
    "-DPRESET_NAME=linux-release"
    "-DCMAKE_TOOLCHAIN_FILE=${./deps/arrowvortex/blank.cmake}"
  ];

  # Patch cmake files to work with Nix
  postPatch = ''
    cp ${./deps/arrowvortex/FindAubio.cmake} cmake/FindAubio.cmake
    cp ${./deps/arrowvortex/FindFFMPEG.cmake} cmake/FindFFMPEG.cmake
    cp ${./deps/arrowvortex/FindStb.cmake} cmake/FindStb.cmake

    substituteInPlace CMakeLists.txt --replace-fail \
      'find_package(Aubio CONFIG NAMES aubio Aubio)' \
      'find_package(Aubio MODULE)'
    substituteInPlace CMakeLists.txt --replace-fail \
      'set(CMAKE_CXX_CLANG_TIDY "clang-tidy;''${tidy_flags}''${tidy_extra}-p=build")' \
      ""
  '';

  # Build/install
  buildPhase = ''
    cmake --build .
  '';
  installPhase = ''
    cmake --install . --prefix "$out"
    runHook postInstall
  '';

  # Patch in preferred assets, create icon, .desktop file
  # Ensure AV gets wrapped to run in the bin folder
  postInstall = ''
    cp -f ${../../extra/itg/beattick.wav} "$out/bin/assets/sound beat tick.wav"
    cp -f ${../../extra/itg/notetick.wav} "$out/bin/assets/sound note tick.wav"
    mv $out/bin/ArrowVortex $out/bin/arrowvortex-together

    mkdir -p $out/share/icons/hicolor/256x256/apps
    magick mogrify -modulate 144,181,92 "$out/bin/assets/arrow vortex icon.png"
    ln -s "$out/bin/assets/arrow vortex icon.png" $out/share/icons/hicolor/256x256/apps/arrowvortex.png

    wrapProgram $out/bin/arrowvortex-together --run 'cd "'"$out"'/bin"'
  '';
  desktopItems = [
    (makeDesktopItem {
      name = "arrowvortex-together";
      desktopName = "ArrowVortex Together";
      genericName = "File editor";
      exec = "arrowvortex-together";
      terminal = false;
      icon = "arrowvortex-together";
      type = "Application";
      comment = "A graphical editor for .sm/.ssc files.";
      startupWMClass = ".arrowvortex-together-wrapped";
    })
  ];

  meta = with lib; {
    homepage = "https://github.com/Cuckson/ArrowVortex-Together";
    description = "Stepmania .sm/.ssc file development tool";
    platforms = platforms.linux;
    license = licenses.gpl3Only;
    #maintainers = with maintainers; [ cerisyl ];
    mainprogram = "arrowvortex-together";
  };
}
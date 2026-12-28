{ 
  stdenv, lib, fetchFromGitHub, makeDesktopItem, copyDesktopItems, makeWrapper,
  alsa-lib, fribidi, pulseaudio, libX11, libxext, libxrandr, libXcursor,
  libXfixes, libXi, libXScrnSaver, libXtst, dbus, ibus, systemd, mesa,
  libxkbcommon, vulkan-headers, vulkan-loader, wayland, wayland-protocols,
  libdrm, libusb1, libdecor, pipewire, libthai, liburing, clang-tools,
  cmake, ninja, pkg-config,
  aubio, ffmpeg, freetype, iir1, libmad, libogg, libGL, sdl3, stb, libvorbis
}: let

  # List of AV and its forks
  av = {
    default = {
      owner = "uvcat7";
      repo  = "ArrowVortex";
      tag   = "1.1.0";
      hash  = "sha256-D+15yLcuxtUVlkPQMtxuRy/sNZlM9w7+eNkFfXqS3I8=";
    };
    together = {
      owner = "Cuckson";
      repo  = "arrowvortex-together";
      tag   = "1.1.0-mp";
      hash  = "sha256-7mKCIWnCM3Aq34IwYG10dV1zd2kLGCtUR7npXNI59PI=";
    };
    sections = {
      owner = "mangoafterdawn";
      repo  = "ArrowVortex";
      rev   = "8981e16";
      hash  = "sha256-wqgPMJQzoJ2tJYsOhkEKANeyYokG34CQiOzKG83EYy0=";
    };
  };

  # Determine which fork to build
  which = "sections";

in stdenv.mkDerivation rec {
  name    = "arrowvortex";
  version = if builtins.hasAttr "tag" av.${which} then av.${which}.tag else av.${which}.rev;
  arch    = "amd64";
  nativeBuildInputs = [ cmake ninja pkg-config copyDesktopItems makeWrapper ];
  buildInputs = [
    alsa-lib fribidi pulseaudio libX11 libxext libxrandr libXcursor
    libXfixes libXi libXScrnSaver libXtst dbus ibus systemd mesa
    libxkbcommon vulkan-headers vulkan-loader wayland wayland-protocols
    libdrm libusb1 libdecor pipewire libthai liburing clang-tools
    # vcpkg deps
    aubio ffmpeg freetype iir1 libmad libogg libGL sdl3 stb libvorbis
  ];

  src = fetchFromGitHub av.${which};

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
  '' + (lib.optionalString (which != "sections") ''
    substituteInPlace CMakeLists.txt --replace-fail \
      'set(CMAKE_CXX_CLANG_TIDY "''${CLANG_TIDY_EXE};''${tidy_flags}''${tidy_extra}-p=build")' \
      ""
  '');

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
    mv $out/bin/ArrowVortex $out/bin/arrowvortex

    mkdir -p $out/share/icons/hicolor/256x256/apps
    ln -s "$out/bin/assets/arrow vortex icon.png" $out/share/icons/hicolor/256x256/apps/arrowvortex.png

    wrapProgram $out/bin/arrowvortex --run 'cd "'"$out"'/bin"'
  '';
  desktopItems = [
    (makeDesktopItem {
      name = "arrowvortex";
      desktopName = "ArrowVortex";
      genericName = "File editor";
      exec = "arrowvortex";
      terminal = false;
      icon = "arrowvortex";
      type = "Application";
      comment = "A graphical editor for .sm/.ssc files.";
      startupWMClass = ".arrowvortex-wrapped";
    })
  ];

  meta = with lib; {
    homepage = "https://arrowvortex.ddrnl.com/";
    description = "Stepmania .sm/.ssc file development tool";
    platforms = platforms.linux;
    license = licenses.gpl3Only;
    #maintainers = with maintainers; [ cerisyl ];
    mainprogram = "arrowvortex";
  };
}
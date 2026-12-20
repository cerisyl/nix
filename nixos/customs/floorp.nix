# have to use patchelfUnstable to support --no-clobber-old-sections
{
  lib, stdenv, fetchurl, wrapGAppsHook3, autoPatchelfHook, alsa-lib, curl,
  dbus-glib, gtk3, libxtst, libva, pciutils, pipewire, adwaita-icon-theme,
  patchelfUnstable, writeText, makeWrapper,
  ffmpeg_7, libglvnd, libgbm, udev, vulkan-loader, libnotify,
  libxscrnsaver, cups, libpulseaudio, libkrb5,
}: let
  binaryName = "floorp";
  version = "12.21.6";

  runtimeLibs = [ 
    ffmpeg_7 libglvnd libgbm udev libva vulkan-loader libnotify
    libxscrnsaver cups curl pciutils pipewire libpulseaudio libkrb5
  ];

  policies = {
    DisableAppUpdate = true;
  };
  policiesJson = writeText "floorp-policies.json" (builtins.toJSON { inherit policies; });

in stdenv.mkDerivation (finalAttrs: {
  inherit version;
  arch = "amd64";
  pname = "floorp-bin-unwrapped";

  src = fetchurl {
    url     = "https://github.com/Floorp-Projects/Floorp/releases/download/v${version}/floorp-linux-x86_64.tar.xz";
    sha256  = "831699e2a04b7a1eefac12740f7b696536b78b32e314daa24c58fe9a81d212e3";
  };

  nativeBuildInputs   = [ wrapGAppsHook3 autoPatchelfHook patchelfUnstable makeWrapper ];
  buildInputs         = [ gtk3 adwaita-icon-theme alsa-lib dbus-glib libxtst ];

  appendRunpaths      = map (p: "${lib.getLib p}/lib") runtimeLibs;

  # Firefox uses "relrhack" to manually process relocations from a fixed offset
  patchelfFlags = [ "--no-clobber-old-sections" ];

  # don't break code signing
  dontFixup = stdenv.hostPlatform.isDarwin;

  installPhase = ''
    runHook preInstall

    # it's disabled, so remove these unused files
    rm -v updater icons/updater.png updater.ini update-settings.ini

    mkdir -p "$out/lib" "$out/bin"
    cp -r . "$out/lib/floorp-bin-${version}"
    wrapProgram "$out/lib/floorp-bin-${version}/floorp" \
      --set MOZ_LEGACY_PROFILES 1 \
      --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath runtimeLibs}"
    ln -s "$out/lib/floorp-bin-${version}/floorp" "$out/bin/floorp"

    # See: https://github.com/mozilla/policy-templates/blob/master/README.md
    mkdir -p "$out/lib/floorp-bin-${version}/distribution";
    ln -s ${policiesJson} "$out/lib/floorp-bin-${version}/distribution/policies.json";

    runHook postInstall
  '';

  passthru = {
    inherit binaryName gtk3;
    applicationName = "Floorp";
    libName = "floorp-bin-${version}";
    withFFmpeg = true;
    withGSSAPI = true;
  };

  meta = with lib; {
    changelog = "https://blog.floorp.app/en/release/${version}.html";
    description = "Fork of Firefox that seeks balance between versatility, privacy and web openness";
    homepage = "https://floorp.app/";
    license = licenses.mpl2;
    platforms = [ "x86_64-linux" ];
    #maintainers = with maintainers; [ cerisyl ];
    mainProgram = "floorp";
    sourceProvenance = with sourceTypes; [ binaryNativeCode ];
  };
})
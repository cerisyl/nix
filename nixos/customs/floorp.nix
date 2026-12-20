# have to use patchelfUnstable to support --no-clobber-old-sections
{
  lib, stdenv, fetchurl, wrapGAppsHook3, autoPatchelfHook, alsa-lib, curl,
  dbus-glib, gtk3, libXtst, libva, pciutils, pipewire, adwaita-icon-theme,
  patchelfUnstable, writeText
}: let
  binaryName = "floorp";
  version = "12.21.6";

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

  nativeBuildInputs   = [ wrapGAppsHook3 autoPatchelfHook patchelfUnstable ];
  buildInputs         = [ gtk3 adwaita-icon-theme alsa-lib dbus-glib libXtst ];
  runtimeDependencies = [ curl pciutils libva.out ];

  appendRunpaths      = [ "${pipewire}/lib"];

  # Firefox uses "relrhack" to manually process relocations from a fixed offset
  patchelfFlags = [ "--no-clobber-old-sections" ];

  # don't break code signing
  dontFixup = stdenv.hostPlatform.isDarwin;

  installPhase = ''
    runHook preInstall

    # it's disabled, so remove these unused files
    rm -v updater icons/updater.png updater.ini update-settings.ini

    mkdir -p "$prefix/lib" "$prefix/bin"
    cp -r . "$prefix/lib/floorp-bin-${version}"
    ln -s "$prefix/lib/floorp-bin-${version}/floorp" "$out/bin/${binaryName}"

    # See: https://github.com/mozilla/policy-templates/blob/master/README.md
    mkdir -p "$out/lib/floorp-bin-${version}/distribution";
    ln -s ${policiesJson} "$out/lib/floorp-bin-${version}/distribution/policies.json";

    runHook postInstall
  '';

  passthru = {
    inherit binaryName;
    applicationName = "Floorp";
    libName = "floorp-bin-${version}";
    ffmpegSupport = true;
    gssSupport = true;
    gtk3 = gtk3;
  };

  meta = with lib; {
    changelog = "https://blog.floorp.app/en/release/${version}.html";
    description = "Fork of Firefox that seeks balance between versatility, privacy and web openness";
    homepage = "https://floorp.app/";
    license = with licenses; [ mpl20 mit ];  # https://github.com/Floorp-Projects/Floorp#-floorp-license-notices-
    platforms = platforms.linux;
    hydraPlatforms = [ ];
    #maintainers = with maintainers; [ cerisyl ];
    mainProgram = "floorp";
    sourceProvenance = with sourceTypes; [ binaryNativeCode ];
  };
})
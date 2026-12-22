{ lib, pkgMap, ... }:
lib.optionalAttrs (pkgMap ? "obs-studio") {
  programs.obs-studio = {
    enable      = true;
    package     = pkgMap.obs-studio;
  };
}

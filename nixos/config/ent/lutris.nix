{ pkgs, pkgMap, lib, ... }:
lib.optionalAttrs (pkgMap ? "lutris") {
  programs.lutris = {
    enable  = true;
    package = pkgMap.lutris;
    winePackages  = [ pkgs.wineWow64Packages.full ];
    extraPackages = with pkgMap; [ winetricks umu-launcher ];
  };
}

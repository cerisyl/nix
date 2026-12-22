{ pkgMap, lib, ... }:
lib.optionalAttrs (pkgMap ? "looking-glass-client") {
  programs.looking-glass-client = {
    enable  = true;
    package = pkgMap.looking-glass-client;
    settings.app.shmFile = "/dev/kvmfr0";
  };
}

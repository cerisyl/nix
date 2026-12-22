{ myHostname, lib, ... }:
lib.optionalAttrs (myHostname != "engrit" && myHostname != "astore") {
  programs.steam = {
    enable = true;
    remotePlay.openFirewall       = true;
    dedicatedServer.openFirewall  = true;
  };
}

{ pkgs, myHostname, lib, ... }:
lib.optionalAttrs (myHostname != "nova" || myHostname != "medea") {
  services.xrdp = {
    enable = true;
    defaultWindowManager = "${pkgs.xfce4-session}/bin/xfce4-session";
  };
}

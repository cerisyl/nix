{ lib, pkgs, myHostname, ... }:
lib.optionalAttrs (myHostname == "engrit") {
  services.dbus = {
    enable = true;
    packages = [ pkgs.bolt ];
  };
  services.hardware.bolt = {
    enable  = true;
    package = pkgs.bolt;
  };
}

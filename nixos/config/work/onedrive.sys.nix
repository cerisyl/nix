{ config, lib, pkgsUnstable, myHostname, ... }:
lib.optionalAttrs (myHostname == "engrit") {
  services.onedrive = {
    enable  = true;
    package = pkgsUnstable.onedrive;
  };
}

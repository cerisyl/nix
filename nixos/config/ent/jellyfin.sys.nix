{ lib, myHostname, ... }:
lib.optionalAttrs (myHostname == "astore") {
  services.jellyfin = {
    enable        = true;
    openFirewall  = true;
  };
}

{ pkgMap, myHostname, lib, ... }:
lib.optionalAttrs (myHostname != "astore" && myHostname != "medea") {
  services.remmina = {
    enable  = true;
    package = pkgMap.remmina;
  };
}

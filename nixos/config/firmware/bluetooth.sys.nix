{ myHostname, lib, ... }:
lib.optionalAttrs (myHostname == "nova" || myHostname == "engrit") {
  hardware.bluetooth = {
    enable      = true;
    powerOnBoot = true;
  };
  services.blueman.enable = true;
}

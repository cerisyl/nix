{ pkgs, myHostname, lib, ... }:
lib.optionalAttrs (myHostname == "engrit") {
  services.xserver.videoDrivers = [ "displaylink" "modesetting" ];
  hardware = {
    graphics.enable = true;
    enableAllFirmware = true;
    opengl.extraPackages = with pkgs; [
      intel-vaapi-driver
      libvdpau-va-gl
      libva-vdpau-driver
      #intel-ocl
      intel-media-driver
    ];
  };
}

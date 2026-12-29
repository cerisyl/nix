{ config, myHostname, lib, ... }:
lib.optionalAttrs (myHostname == "lux") {
  # Enable OpenGL
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  # Load nvidia driver for Xorg and Wayland
  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.nvidia = {
    package         = config.boot.kernelPackages.nvidiaPackages.stable;
    open            = true;  # Use the NVidia open source kernel module
    nvidiaSettings  = false; # Enable the Nvidia settings GUI (nvidia-settings)
    powerManagement = {
      enable = false;       # Nvidia power management
      finegrained = false;  # Turns off GPU when not in use
    };
  };
}
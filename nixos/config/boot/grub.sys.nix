{ pkgs, myHostname, ... }: let
  hostOptions = {
    lux = {
      kernelPackages        = pkgs.linuxPackages;
      initrd.kernelModules  = [ "nvidia" "nvidia_modeset" "nvidia_uvm" "nvidia_drm" ];
    };
    nova = {
      initrd.kernelModules  = [ "i915" ];
    };
    engrit = {
      initrd.kernelModules  = [ "i915" ];
      extraModprobeConfig   = "options snd_hda_intel power_save=1";
    };
    medea   = {};
    astore  = {};
    vm      = {};
  };
in {
  boot = {
    kernelParams = [
      "quiet" "splash" "boot.shell_on_fail" "loglevel=3"
      "rd.systemd.show_status=false" "rd.udev.log_level=3" "udev.log_priority=3"
    ];
    consoleLogLevel = 0;
    loader = {
      # efi.canTouchEfiVariables = true;
      timeout = 0;
      grub = {
        enable          = true;
        devices         = [ "nodev" ];
        efiSupport      = true;
        useOSProber     = true;
        timeoutStyle    = "hidden";
        backgroundColor = "#1a1a1f";
        splashImage     = null;
        #theme           = "/run/current-system/sw/share/themes/current-grub";
        efiInstallAsRemovable = true;
      };
    };
  } // hostOptions."${myHostname}";
}

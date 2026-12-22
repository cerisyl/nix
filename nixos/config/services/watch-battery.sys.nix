{ myHostname, lib, ... }:
lib.optionalAttrs (myHostname == "nova" || myHostname == "engrit") {
  systemd.user.services.watchbattery = {
    enable      = true;
    description = "Watch battery life";
    after       = [ "network.target" ];
    serviceConfig = {
      Type        = "simple";
      ExecStart   = "/home/ceri/.nix/extra/services/watch-battery.sh";
      Restart     = "always";
      RestartSec  = 3;
    };
    wantedBy = [ "default.target" ];
  };
}

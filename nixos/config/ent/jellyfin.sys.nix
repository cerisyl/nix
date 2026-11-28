{ myHostname, ... }:
if (myHostname == "astore") then {
  services.jellyfin.enable = {
    enable        = true;
    openFirewall  = true;
  };
} else {}

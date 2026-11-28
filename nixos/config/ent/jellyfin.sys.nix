{ myHostname, ... }:
if (myHostname == "astore") then {
  services.jellyfin = {
    enable        = true;
    openFirewall  = true;
  };
} else {}

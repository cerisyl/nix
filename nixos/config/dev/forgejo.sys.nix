{ pkgs, config, myHostname, lib, ... }: let
  domain = "192.168.200.240";
  port = 3000;
  aneksajo = pkgs.callPackage
    (import "${pkgs.path}/pkgs/by-name/fo/forgejo/generic.nix" {
      version     = "17.0.4-git-annex0";
      lts         = true;
      hash        = "sha256-kRbUHXBQZ9ZSP7Zq6uN7xdfXWGJjJs2iiqP48KG2tdI=";
      npmDepsHash = "sha256-drDekUhIeYEWNxsxHC5I7qrTbkf7e9ObWvg9steuzao=";
      vendorHash  = "sha256-ijZs27g3zv1ND1dcxhEzAZSoZWcOP0OTI7lvqhRNrwA=";
    })
    {
      fetchFromCodeberg = args: pkgs.fetchFromCodeberg (args // {
        owner = "forgejo-aneksajo";
        repo = "forgejo-aneksajo";
      });
    };
in lib.optionalAttrs (myHostname == "astore") {
  services.postgresql.enable = true;
  services.forgejo = {
    enable        = true;
    package       = aneksajo;
    stateDir      = "/mnt/share/git";
    lfs.enable    = true;
    database.type = "postgres";
    settings = {
      annex.ENABLED = true;
      server = {
        DOMAIN      = domain;
        ROOT_URL    = "http://${domain}:${toString port}";
        HTTP_ADDR   = domain;
        HTTP_PORT   = port;
        DISABLE_SSH = true;
      };
      DEFAULT.APP_NAME = "";
      repository.DEFAULT_BRANCH = "main";
    };
  };
  systemd.services.forgejo.path = [ pkgs.git-annex ];
  environment.systemPackages = [ pkgs.git-annex aneksajo ];
}
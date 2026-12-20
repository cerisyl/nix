{ myHostname, homedir, lib, libutils, ... }: let
  removeLaunchers = [
    "btop"
    "cups"
    "kitty"
    "micro"
    "nixos-manual"
    "org.pulseaudio.pavucontrol"
    "panel-preferences"
    "thunar"
    "thunar-bulk-rename"
    "thunar-settings"
    "syncthing-ui"
    "volctl"
    "winetricks"
    "XColor"
    "xfce4-about"
    "xfce-backdrop-settings"
    "xfce4-notifyd-config"
    "xfce4-power-manager"
    "xfce4-screensaver-preferences"
    "xfce-wm-settings"
    "xfce-wmtweaks-settings"
    "xfce-workspaces-settings"
    "xfce4-screenshooter"
  ];
  mappedRemovals = builtins.listToAttrs (map (name: {
    inherit name;
    exec = name;
    value = {
      inherit name;
      noDisplay = true;
    };
  }) removeLaunchers);

  # Used when removeLaunchers simply doesn't cut it.
  # These files go into .local/share/applications
  overwrite = name: filename: exec: { inherit name filename exec; };
  overwriteLaunchers = [
    #overwrite Name                     .desktop file                     Exec (true if == .desktop file)
    (overwrite "Accessibility"          "xfce4-accessibility-settings"    true)
    (overwrite "Appearance"             "xfce-ui-settings"                "xfce4-appearance-settings")
    (overwrite "Birdtray"               "com.ulduzsoft.Birdtray.desktop"  "birdtray")
    (overwrite "Color Profiles"         "xfce4-color-settings"            true)
    (overwrite "Dropbox"                "dropbox"                         true)
    (overwrite "Default Applications"   "xfce4-mime-settings"             true)
    (overwrite "Keyboard"               "xfce-keyboard-settings"          "xfce4-keyboard-settings")
    (overwrite "Log Out"                "xfce4-session-logout"            true)
    (overwrite "Mail Reader"            "xfce4-mail-reader"               "exo-open --launch MailReader %u")
    (overwrite "Mouse and Touchpad"     "xfce-mouse-settings"             "xfce4-mouse-settings")
    (overwrite "Session and Startup"    "xfce-session-settings"           "xfce4-session-settings")
    (overwrite "Settings Editor"        "xfce4-settings-editor"           true)
    (overwrite "Settings Manager"       "xfce4-settings-manager"          true)
    (overwrite "Web Browser"            "xfce4-web-browser"               "exo-open --launch WebBrowser %u")
    (overwrite "Rofi"                   "rofi"                            "rofi -show")
    (overwrite "Rofi Theme Selector"    "rofi-theme-selector"             true)
    (overwrite "Syncthing Tray"         "syncthingtray"                   "syncthingtray --wait --single-instance")
    (overwrite "Discord"                "discord"                         true)
    (overwrite "LibreOffice"            "startcenter"                     "libreoffice")
    (overwrite "LibreOffice Base"       "base"                            "libreoffice --base")
    (overwrite "LibreOffice Draw"       "draw"                            "libreoffice --draw")
    (overwrite "LibreOffice Math"       "math"                            "libreoffice --math")
    (overwrite "LibreOffice Impress"    "impress"                         "libreoffice --impress")
  ];
  mappedOverwrites = builtins.listToAttrs (map (obj: {
    name = ".local/share/applications/${obj.filename}.desktop";
    value.text = ''
      [Desktop Entry]
      Name=${obj.name}
      Type=Application
      Exec=${if obj.exec == true then obj.filename else obj.exec}
      NoDisplay=true
    '';
  }) overwriteLaunchers);

  # Get host ID
  hostID = libutils.getHostId myHostname;

  # Shortened command/helpers for launchers
  # GPU command stuff
  gpuShPath = "${homedir}/.nix/extra/zshfx/gpu";
  gpuCmd = cmd: (if myHostname == "lux"
    then ''sh -c "sh ${gpuShPath} run ${cmd};"''
    else cmd);

  # Shortcut to play sounds while running a command
  srun = (sound: (cmd: ''sh -c "canberra-gtk-play -i ${sound} && ${cmd}"''));

  # Misc
  codeSync = "${homedir}/sync/main/code";
  discordArgs = "--enable-blink-features=MiddleClickAutoscroll --disable-smooth-scrolling";

  custom = init: name: filename: exec: icon: { inherit init name filename exec icon; };
  customLaunchers = [
    #       init      Name                    .desktop file                     Exec (true if == .desktop file)                         Icon (true if == .desktop file)
    # ________________________________________________________________________________________________________________________________________________________________
    # core
    (custom "ln..e"   "Email"                 "thunderbird"                     true                                                    "ceri-email")
    (custom "lname"   "KeePassXC"             "org.keepassxc.KeePassXC"         "keepassxc"                                             "ceri-pass")
    (custom "lname"   "Log Off"               "logout"                          (srun "desktop-logout" "xfce4-session-logout --logout") "ceri-logout")
    (custom "lname"   "Lock"                  "lock"                            (srun "desktop-logout" "xflock4")                       "ceri-lock")
    (custom "lname"   "Restart"               "restart"                         (srun "system-shutdown" "reboot")                       "ceri-reboot")
    (custom "lname"   "Shutdown"              "shutdown"                        (srun "system-shutdown" "shutdown now")                 "ceri-shutdown")
    (custom "lname"   "xnviewmp"              "xnviewmp"                        "xnviewmp"                                              "ceri-images")
    # core (laptop)
    (custom ".n.me"   "Suspend"               "suspend"                         (srun "desktop-logout" "systemctl suspend")             "ceri-suspend")
    (custom ".n.me"   "Hibernate"             "hibernate"                       (srun "desktop-logout" "systemctl hibernate")           "ceri-hibernate")
    # create
    (custom "l...."   "Blender"               "blender"                         (gpuCmd "blender %f")                                   true)
    (custom "ln..."   "Fade In"               "fadein"                          "fadein %f"                                             "fade-in")
    (custom "ln..."   "Kdenlive"              "org.kde.kdenlive"                (gpuCmd "kdenlive")                                     "ceri-kden")
    (custom "ln..."   "OBS Studio"            "com.obsproject.Studio"           "obs"                                                   "ceri-obs")
    # ent
    (custom "lnam."   "Deluge"                "deluge"                          true                                                    "ceri-deluge")
    (custom "ln..."   "Dolphin Emulator"      "dolphin-emu"                     true                                                    true)
    (custom "ln..."   "ITGmania"              "itgmania"                        (gpuCmd "itgmania")                                     "ceri-itg")
    (custom "ln..."   "Minecraft"             "org.prismlauncher.PrismLauncher" (gpuCmd "prismlauncher")                                "ceri-mc")
    (custom "ln..."   "Steam"                 "steam"                           true                                                    "ceri-steam")
    #(custom "ln..e"   "Tauon"                 "tauonmb"                         "tauon"                                                 "ceri-music")
    (custom "lname"   "VLC Media Player"      "vlc"                             true                                                    "ceri-media")
    # soc
    (custom "ln..."   "Discord"               "discord"                         "discord ${discordArgs}"                                "ceri-cord")
    # tools
    (custom "ln..e"   "Word"                  "writer"                          "libreoffice --writer"                                  "ceri-word")
    (custom "ln..e"   "Excel"                 "calc"                            "libreoffice --calc"                                    "ceri-excel")
    (custom "ln..e"   "Wine"                  "wine"                            true                                                    true)
    # util
    (custom "ln..."   "Discord Chat Exporter" "discordchatexporter"             true                                                    "ceri-cord")
    # vm
    (custom "l...."   "Looking Glass"         "looking-glass-client"            "looking-glass-client -s -m 97"                         "looking-glass")
    (custom "lname"   "VM Manager"            "virt-manager"                    true                                                    "ceri-vm")
    # wm
    (custom "lname"   "File Manager"          "xfce4-file-manager"              "exo-open --launch FileManager %u"                      "ceri-files")
    # ________________________________________________________________________________________________________________________________________________________________
    # projects
    (custom "ln..."   "cering.dev"            "webdev"                          "codium ${codeSync}/cering_dev"                         "${codeSync}/cering_dev/static/favicon.svg")
    (custom "ln..."   "neobudget"             "neobudget"                       "codium ${codeSync}/neobudget"                          "${codeSync}/neobudget/static/favicon.svg")
    (custom "lname"   "NixOS Config"          "nixconf"                         "codium ${homedir}/.nix"                                "ceri-start")
  ];

  # Only import packages containing the hostID in the init string
  filteredCustoms = builtins.filter (entry:
    lib.strings.hasInfix hostID entry.init
  ) customLaunchers;

  mappedCustoms = builtins.listToAttrs (map (obj: {
    name = ".local/share/applications/${obj.filename}.desktop";
    value.text = ''
      [Desktop Entry]
      Name=${obj.name}
      Type=Application
      Exec=${if obj.exec == true then obj.filename else obj.exec}
      Icon=${if obj.icon == true then obj.filename else obj.icon}
    '';
  }) filteredCustoms);

  # Windows 11 command (command varies by host)
  win11Cmd = {
    lux     = ''sh -c "sh ${gpuShPath} vm; virsh --connect qemu:///system start win11; looking-glass-client -s -m 97 -F;"'';
    nova    = "virt-manager --connect qemu:///system --show-domain-console win11";
    astore  = "virt-manager --connect qemu:///system --show-domain-console win11";
    engrit  = "remmina /home/ceri/.local/share/remmina/win11.remmina";
    vm      = "virt-manager --connect qemu:///system --show-domain-console win11";
  };
  winLauncher = ''
    [Desktop Entry]
    Name=Windows 11
    Type=Application
    Exec=${win11Cmd.${myHostname}}
    Icon=ceri-win
    ${if myHostname == "astore" then "NoDisplay=true" else ""}
  '';

in {
  # Create custom launchers here
  xdg.desktopEntries = mappedRemovals;
  home.file = {
    ".local/share/applications/floorp.desktop".source = ../../../extra/launchers/floorp.desktop;
    ".local/share/applications/win11.desktop".text = winLauncher;
  } // mappedOverwrites // mappedCustoms;
}

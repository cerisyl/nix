{ myHostname, lib, ... }:
lib.optionalAttrs (myHostname == "lux" || myHostname == "nova") {
  programs.nixcord = {
    enable = true;
    discord.phoenix = {
      enable = true;
      clientMod = "sunbird";
    };
    config.plugins.sunbird = {
      call-timer.enable             = true;
      clear-urls.enable             = true;
      disable-call-idle.enable      = true;
      favorite-anything.enable      = true;
      fix-embeds.enable             = true;
      gif-paste.enable              = true;
      hide-composer-buttons.enable  = true;
      #mention-avatars.enable      = true;
      more-quick-reactions.enable   = true;
      no-ads.enable                 = true;
      no-f1.enable                  = true;
      no-profile-themes.enable      = true;
      no-reply-mention.enable       = true;
      no-telemetry.enable           = true;
      pin-dms.enable                = true;
      preview-message.enable        = true;
      read-all.enable               = true;
      reverse-image-search.enable   = true;
      send-timestamps.enable        = true;
      valid-user.enable             = true;
      view-icons.enable             = true;
      fakenitro = {
        enable                      = true;
        enableAppearanceBypass      = false;
        enableStreamQualityBypass   = false;
      };
      keyword-notify = {
        enable    = true;
        keywords  = "/ceri(ng|streams)?/i";
        scope     = "all";
      };
    };

    #config = {
    #  useQuickCss = true;
    #  frameless   = false;
    #  plugins = {
    #    alwaysTrust.enable          = true;
    #    betterGifPicker.enable      = true;
    #    betterSessions.enable       = true;
    #    callTimer.enable            = true;
    #    copyFileContents.enable     = true;
    #    ClearURLs.enable            = true;
    #    crashHandler.enable         = true;
    #    disableCallIdle.enable      = true;
    #    fixImagesQuality.enable     = true;
    #    fixYoutubeEmbeds.enable     = true;
    #    noReplyMention.enable       = true;
    #    noUnblockToJump.enable      = true;
    #    shikiCodeblocks.enable      = true;
    #    unindent.enable             = true;
    #    userMessagesPronouns.enable = true;
    #    validUser.enable            = true;
    #    youtubeAdblock.enable       = true;
    #  };
    #};
  };
}

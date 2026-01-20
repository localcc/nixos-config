{
  inputs,
  lib,
  config,
  ...
}:
let
  cfg = config.umbriel;
in
{
  options = {
    umbriel = {
      enable = lib.mkEnableOption "umbriel";

      sessionPackage = lib.mkOption {
        type = lib.types.package;
        description = "Session package to add to the greeter";
      };
    };
  };

  config = lib.mkIf cfg.enable {
    programs.dconf.enable = true;
    services.gvfs.enable = true;

    services.displayManager = {
      sessionPackages = [ cfg.sessionPackage ];
      defaultSession = "umbriel";
      noctalia-greeter = {
        enable = true;
        settings = {
          cursor.size = 24;
          keyboard.layout = "us";
        };
      };
    };
  };
}

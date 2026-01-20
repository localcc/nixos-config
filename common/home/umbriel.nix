{
  inputs,
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.umbriel;
in
{
  options = {
    umbriel = {
      enable = lib.mkEnableOption "umbriel";

      wallpaper = lib.mkOption {
        type = lib.types.path;
        description = "Wallpaper to use";
      };

      outputs = lib.mkOption {
        type = lib.types.attrsOf lib.types.anything;
        description = "Outputs settings";
        default = { };
      };
    };
  };

  imports = [
    inputs.umbriel.homeModules.default
    inputs.noctalia.homeModules.default
  ];

  config = lib.mkIf cfg.enable {
    programs.umbriel = {
      enable = true;
      package =
        (inputs.umbriel.packages.${pkgs.stdenv.system}.default.override {
          wlroots_0_20 = pkgs.wlroots_0_20.overrideAttrs (old: {
            patches = (old.patches or [ ]) ++ [ (inputs.self + /patches/wlroots-cursor-luminance.patch) ];
          });
        }).overrideAttrs
          (old: {
            patches = (old.patches or [ ]) ++ [
              (inputs.self + /patches/umbriel-mhc2-hdr-calibration.patch)
              (inputs.self + /patches/umbriel-hdr-brightness.patch)
              (inputs.self + /patches/umbriel-scoped-egl-vendors.patch)
              (inputs.self + /patches/umbriel-sdr-gamut-wideness.patch)
            ];
          });
      settings = {
        general.autostart = [ "noctalia" ];
        include.optional.files = [ "noctalia.toml" ];

        output = cfg.outputs;

        layout = {
          gap = 4;
          extent_presets = [
            0.333
            0.5
            0.667
          ];
          scrolling = {
            default_extent_fraction = 0.5;
          };
        };

        workspace = [
          {
            name = "Stacking";
            layout.mode = "stacking";
          }
        ];

        window_rule = [
          {
            match.layout = "stacking";
            title_bar = "on";
          }
          {
            match.app_id = "dev.noctalia.UmbrielSharePicker";
            default_floating = true;
          }
          {
            match.app_id = "com.onepassword.OnePassword";
            default_floating = true;
          }
          {
            match.app_id = "org.telegram.desktop";
            title_bar = "off";
          }
        ];

        keybinds = {
          "Mod" = "spawn noctalia msg panel-toggle launcher";
          "Mod+Tab" = "overview-toggle";
          "Alt+Tab" = {
            action = "spawn noctalia msg window-switcher hold";
            repeat = false;
          };
          "Shift+Alt+Tab" = {
            action = "spawn noctalia msg window-switcher hold";
            repeat = false;
          };
          "Mod+T" = "spawn alacritty";
          "Mod+Q" = "window-close";
          "Alt+F4" = "window-close";

          "Mod+W" = "column-toggle-tabbed";
          "Mod+R" = "window-cycle-primary-extent";
          "Mod+F" = "window-toggle-maximize";
          "Mod+Shift+F" = "window-toggle-fullscreen";

          "Mod+WheelDown" = "window-focus-or-workspace-down";
          "Mod+WheelUp" = "window-focus-or-workspace-up";
          "Mod+Shift+WheelDown" = "window-focus-right";
          "Mod+Shift+WheelUp" = "window-focus-left";

          "Mod+Left" = "window-focus-left";
          "Mod+Right" = "window-focus-right";
          "Mod+Up" = "window-focus-or-workspace-up";
          "Mod+Down" = "window-focus-or-workspace-down";

          "Ctrl+Mod+Left" = "window-move-left";
          "Ctrl+Mod+Right" = "window-move-right";
          "Ctrl+Mod+Up" = "window-move-or-workspace-up";
          "Ctrl+Mod+Down" = "window-move-or-workspace-down";

          "Ctrl+Mod+Shift+T" = "window-toggle-pinned";

          "Mod+BracketRight" = "window-consume-right";
          "Mod+BracketLeft" = "window-consume-left";

          "Mod+L" = "spawn noctalia msg session lock";

          "Print" = "spawn noctalia msg screenshot-region";

          "XF86AudioRaiseVolume" = {
            action = "spawn noctalia msg volume-up";
            allow_when_locked = true;
          };
          "XF86AudioLowerVolume" = {
            action = "spawn noctalia msg volume-down";
            allow_when_locked = true;
          };
          "XF86MonBrightnessDown" = {
            action = "spawn noctalia msg brightness-down 10";
            allow_when_locked = true;
          };
          "XF86MonBrightnessUp" = {
            action = "spawn noctalia msg brightness-up 10";
            allow_when_locked = true;
          };

          "Ctrl+Shift+Space" = "spawn 1password --quick-access";
        };

        input = {
          touchpad = {
            tap = false;
            natural_scroll = true;
          };
          keyboard = {
            layout = "us,ru";
            options = "grp:win_space_toggle";
          };
          mouse = {
            accel_profile = "flat";
            sensitivity = 0.5;
          };
          cursor = {
            follows_focus = false;
            theme = "BreezeX-RosePine-Linux";
            size = 24;
          };
        };

        appearance = {
          corner_radius = 0;
          border_width = 3;
          shadow = {
            enabled = true;
            softness = 20;
          };
          title_bar = {
            button_glyph = "always";
            button_position = "left";
            title_align = "center";
          };
        };
      };
    };

    programs.noctalia = {
      enable = true;
      package = inputs.noctalia.packages.${pkgs.stdenv.system}.default.overrideAttrs (old: {
        patches = (old.patches or [ ]) ++ [
          (inputs.self + /patches/noctalia-umbriel-hdr-brightness.patch)
          (inputs.self + /patches/noctalia-no-switcher-warp.patch)
        ];
      });
      settings = {
        brightness = {
          enable_ddcutil = true;
          monitor = {
            "ATNA40CU05-0".backend = "umbriel";
            "Mi Monitor".backend = "ddcutil";
          };
        };
        bar.default = {
          center = [ ];
          end = [
            "media"
            "tray"
            "network"
            "bluetooth"
            "volume"
            "brightness"
            "battery"
            "session"
            "clock"
            "notifications"
            "control-center"
          ];
          margin_ends = 0;
          radius = 0;
          start = [ "workspaces" ];
          thickness = 28;
        };

        control_center.sidebar_section = "none";

        lockscreen = {
          edge_smoothness = 0.3;
          transition = [ "pixel" ];
          transition_duration = 300;
        };
        lockscreen_widgets.enabled = false;

        idle = {
          behavior_order = [
            "lock"
            "screen-off"
          ];
          behavior.lock = {
            enabled = true;
            timeout = 600;
            action = "lock";
          };
          behavior."screen-off" = {
            enabled = true;
            timeout = 660;
            locked_timeout = 60;
            action = "screen_off";
          };
        };

        shell = {
          polkit_agent = true;
          greeter_sync.auto_sync = true;
          corner_radius_scale = 0.5;
          screen_time_enabled = true;

          animation.speed = 1.3;
          launcher.layout = "simple";
          panel.open_near_click_control_center = true;
          screenshot = {
            confirm_region = true;
            show_cursor = true;
          };
          window_switcher = {
            mru = true;
            style = "carousel";
          };
        };

        theme = {
          builtin = "Rosé Pine";
          community_palette = "Oxocarbon";
          mode = "dark";
          source = "wallpaper";
          wallpaper_scheme = "m3-fruit-salad";
          templates = {
            enable_builtin_templates = true;
            builtin_ids = [
              "luciole"
              "umbriel"
            ];
          };
        };

        wallpaper = {
          # directory = "/home/kate/Downloads/wallpapers";
          default.path = cfg.wallpaper;
          last.path = cfg.wallpaper;
          monitors = lib.map (m: {
            name = m;
            value = {
              path = cfg.wallpaper;
            };
          }) (builtins.attrNames cfg.outputs);
        };

        widget = {
          media.album_art_only = true;
          network.show_label = false;
        };
      };
    };

    xdg.portal = {
      enable = true;
      extraPortals = with pkgs; [
        inputs.umbriel.packages.${system}.xdg-desktop-portal-umbriel
        kdePackages.xdg-desktop-portal-kde
      ];
    };

    home.pointerCursor = {
      name = "BreezeX-RosePine-Linux";
      package = pkgs.rose-pine-cursor;

      gtk.enable = true;
      x11.enable = true;
      size = 32;
    };

    dconf.settings = {
      # appearance
      "org/gnome/desktop/interface" = {
        color-scheme = "prefer-dark";
        enable-hot-corners = false;
        gtk-enable-primary-paste = false;
      };
    };
  };
}

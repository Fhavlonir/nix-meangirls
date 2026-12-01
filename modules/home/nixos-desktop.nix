{
  config,
  inputs,
  ...
}: {
  flake.modules.nixos.home-desktop = {
    imports = [
      inputs.home-manager.nixosModules.home-manager
      inputs.self.modules.nixos.home
    ];

    home-manager = {
      users.${config.vars.username} = {
        imports = with config.flake.modules.homeManager; [
          apps
          stylix
          cli-tools
        ];
        programs.fuzzel = {
          enable = true;
        };
        services = {
          mpd = {
            enable = true;
            musicDirectory = "/home/${config.vars.username}/Music";
          };
          mpdris2-rs = {
            enable = true;
            notifications.enable = true;
          };
        };
        wayland.windowManager.sway = {
          enable = true;

          config = {
            input."*".xkb_layout = "se";
            menu = "fuzzel";
            terminal = "ghostty";
            modifier = "Mod4";
            gaps = {
              inner = 10;
              outer = 10;
              smartBorders = "on";
              smartGaps = "on";
            };
            window.titlebar = false;
          };
        };
      };
    };
  };
}

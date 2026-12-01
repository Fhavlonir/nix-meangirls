{
  config,
  inputs,
  ...
}: let
  targetSystem = "aarch64-darwin";

  inherit (config) vars;

  reginaAspects = with config.flake.modules.darwin; [
    common
    home
    darwin-desktop
    inputs.determinate.darwinModules.default
    #rftg
  ];

  reginaInline = {
    lib,
    pkgs,
    ...
  }: {
    networking.hostName = "regina";
    networking.computerName = "regina";
    nix.enable = false;
    determinateNix = {
      enable = true;
      customSettings = {
        eval-cores = 0;
        extra-experimental-features = ["parallel-eval"];
        extra-trusted-users = [vars.username];
        extra-trusted-substituters = ["https://nix-community.cachix.org"];
        extra-trusted-public-keys = [
          "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        ];
        builders-use-substitutes = true;
        use-case-hack = false;
      };

      determinateNixd = {
        builder.state = "enabled";
      };
    };

    launchd.user.agents.mpd-now-playable = {
      command = "${lib.getExe' pkgs.uv "uvx"} --python ${lib.getExe pkgs.python313} mpd-now-playable@1.6.2";
      serviceConfig = {
        RunAtLoad = true;
        KeepAlive = true;
        StandardOutPath = "/tmp/mpd-now-playable.log";
        StandardErrorPath = "/tmp/mpd-now-playable.log";
      };
    };
    homebrew = {
      enable = true;
      taps = [
        "Sikarugir-App/sikarugir"
      ];
      brews = [
        "mpd"
      ];
      casks = [
        "Sikarugir-App/sikarugir/sikarugir"
        "firefox"
        "gimp"
        "helium-browser"
        "inkscape"
        "openmw"
        "openttd"
        "steam"
        "windows-app"
        "yubico-authenticator"
      ];
    };
    system.stateVersion = 6;
    system.primaryUser = vars.username;
    security.pam.services.sudo_local.touchIdAuth = true;
  };

  reginaModules = reginaAspects ++ [reginaInline];
in {
  flake.darwinConfigurations.regina = inputs.nix-darwin.lib.darwinSystem {
    system = targetSystem;
    modules = reginaModules;
  };
}

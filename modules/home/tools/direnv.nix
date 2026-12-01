{
  flake.modules.homeManager.direnv = {
    programs.direnv = {
      enable = true;
      enableFishIntegration = true;
      silent = true;
      nix-direnv.enable = true;
    };
  };
}

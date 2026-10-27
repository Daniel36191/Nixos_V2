{
  config,
  lib,
  pkgs,
  ...
}:
let
  mod = config.mod.appimage;
in
{
  config = lib.mkIf mod.enable {
    programs.appimage = {
      enable = true;
      binfmt = true;
      package = pkgs.appimage-run.override {
        ## Depends on nixd module
        extraPkgs = pkgs: config.programs.nix-ld.libraries;
      };
    };
  };
}

{
  config,
  lib,
  ...
}:
let
  mod = config.mod.dux-files;
in
{
  config = lib.mkIf mod.enable {
    programs.dux-files = {
      enable = true;
      systemd.enable = true;
      portal.enable = true;
    };
  };
}

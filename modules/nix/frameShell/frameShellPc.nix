{
  config,
  lib,
  inputs,
  var,
  ...
}:
let
  mod = config.mod.frameShell.frameShellPc;
in
{
  config = lib.mkIf mod.enable {
    services.frame-shell = {
      enable = true;
      inputUsers = [ var.username ];
      steamPackage = config.programs.steam.package;
      settings = {
        openvr-compat-path = "${inputs.frame-shell.packages.x86_64-linux.xrizer}/lib/xrizer";
      };
    };
  };
}

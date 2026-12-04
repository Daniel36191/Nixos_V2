{
  config,
  lib,
  pkgs,
  ...
}:
let
  mod = config.mod.frameShell;
in
{
  config = lib.mkIf mod.enable {
    services.udev.packages = [
      (pkgs.writeTextFile {
        name = "frame-shell-input-rules";
        text = ''
          SUBSYSTEM=="misc", KERNEL=="uinput", TAG+="uaccess", OPTIONS+="static_node=uinput"
        '';
        destination = "/etc/udev/rules.d/70-frame-shell-input.rules";
      })
    ];
  };
}

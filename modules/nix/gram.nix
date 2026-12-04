{
  config,
  lib,
  rolling,
  ...
}:
let
  mod = config.mod.gram;
in
{
  config = lib.mkIf mod.enable {
    environment.systemPackages = with rolling; [
      gram
      nodejs_26
      vscode-json-languageserver
      prettier
      package-version-server
      vtsls # TS
      tailwindcss-language-server
      eslint
      rust-analyzer
      clang-tools
      bash-language-server
      lemminx
    ];
  };
}

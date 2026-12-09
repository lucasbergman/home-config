{ pkgs, ... }:
let
  bestLineWidth = 88;
in
{
  projectRootFile = "flake.nix";
  programs = {
    black.enable = true;
    isort.enable = true;
    nixfmt.enable = true;
    prettier = {
      enable = true;
      settings = {
        printWidth = bestLineWidth;
        proseWrap = "always";
      };
    };
    shfmt = {
      enable = true;
      indent_size = 4;
    };
    stylua = {
      enable = true;
      settings = {
        column_width = bestLineWidth;
        indent_type = "Spaces";
        indent_width = 2;
      };
    };
  };

  settings.formatter = {
    black.options = [ "--line-length=${builtins.toString bestLineWidth}" ];
  };
}
